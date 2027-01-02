import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/audio_engine_provider.dart';
import '../../../app/error_reporting.dart';
import '../../../app/storage_availability_provider.dart';
import '../../../core/audio/audio_engine.dart';
import '../../../core/audio/audio_engine_failure.dart';
import '../../../core/audio/system_controls.dart';
import '../../../core/music/music_models.dart';
import '../../library/application/library_controller.dart';
import '../domain/playback_session_repository.dart';
import 'library_continuation.dart';
import 'playback_controller.dart' as transport;
import 'playback_session_state.dart';
import 'playback_state.dart' as transport;
import 'queue_edits.dart';
import 'shuffle_pass_planner.dart';

export 'playback_session_state.dart' show PlaybackSessionState;

final playbackProvider =
    NotifierProvider<PlaybackSessionController, PlaybackSessionState>(
      PlaybackSessionController.new,
    );
final shuffleRandomProvider = Provider<Random>((ref) => Random());

class PlaybackSessionController extends Notifier<PlaybackSessionState> {
  int _sequence = 0;
  int _generation = 0;
  bool _bound = false;
  String? _activeEntryId;
  bool _acceptCompletion = false;

  /// Kept while playing, to continue after a song that fails.
  bool _playRequested = false;
  final _failedEntries = <String>{};
  final _continuation = LibraryContinuation();
  String? _lastVisitedEntryId;
  ({
    String entryId,
    String trackId,
    String? previousEntryId,
    String? previousVisitedId,
    List<String> previousHistory,
    String lastPlayedId,
  })?
  _continuationCandidate;
  Duration _listened = Duration.zero;
  Duration? _seekTarget;
  late final _shufflePlanner = ShufflePassPlanner(
    ref.read(shuffleRandomProvider),
  );
  int get _position =>
      state.restoredPosition?.inSeconds ??
      (_bound
          ? ref.read(transport.playbackControllerProvider).position.inSeconds
          : 0);
  LibraryController get _library => ref.read(libraryProvider.notifier);
  transport.PlaybackController get _transport =>
      ref.read(transport.playbackControllerProvider.notifier);

  void _resetRecovery() {
    _failedEntries.clear();
    _continuation.reset();
    _continuationCandidate = null;
  }

  @override
  PlaybackSessionState build() {
    ref.listen(storageAvailabilityProvider, (previous, availability) {
      final track = state.current;
      if (track != null &&
          !availability.isAvailable(track) &&
          (previous?.isAvailable(track) ?? true)) {
        reportFailure(AudioEngineFailure.storageUnavailable);
      }
    });
    ref.listen(visibleLibraryProvider.select((value) => value.lookup), (
      _,
      lookup,
    ) {
      _applyLibrary(lookup);
    });
    ref.onDispose(() => _generation++);
    return PlaybackSessionState(
      lookup: ref.read(visibleLibraryProvider).lookup,
    );
  }

  /// Selects the queue saved in an earlier run, paused. The engine opens its
  /// source only when the Listener resumes it.
  void restore(SavedPlaybackSession saved) {
    final hasEntry = saved.cursor >= 0;
    _lastVisitedEntryId = hasEntry ? saved.entries[saved.cursor].id : null;
    state = state.copyWith(
      entries: saved.entries,
      orderedEntries: saved.orderedEntries,
      previousEntryIds: saved.previousEntryIds,
      cursor: saved.cursor,
      shuffle: saved.shuffle,
      repeat: saved.repeat,
      continueAfterAlbum: saved.continueAfterAlbum,
      restoredPosition: () => hasEntry ? saved.position : null,
    );
  }

  void _bindTransport() {
    if (_bound) return;
    _bound = true;
    ref.listen(transport.playbackControllerProvider, _transportChanged);
    final engine = ref.read(audioEngineProvider);
    if (engine case AudioEngineCompletionEvents(:final completed)) {
      _listen(completed, (_) => _completeTrack());
    }
    if (engine case AudioEngineSystemControls(:final systemCommands)) {
      _listen(systemCommands, _applySystemCommand);
    }
    _listen(ref.read(audioDisconnectionsProvider), (_) => _cancelResume());
  }

  void _listen<T>(Stream<T> events, void Function(T event) onEvent) {
    final subscription = events.listen((event) {
      if (ref.mounted) onEvent(event);
    }, onError: _report);
    ref.onDispose(() => unawaited(subscription.cancel().catchError(_report)));
  }

  /// Whether the engine has the source of the current entry open.
  bool get _isCurrentOpen =>
      _bound &&
      _activeEntryId == state.currentEntry?.id &&
      ref.read(transport.playbackControllerProvider).source ==
          state.currentSource;

  /// Also updates what the interface shows until the engine starts playing.
  void _requestPlay(bool isRequested) {
    _playRequested = isRequested;
    final willPlay = isRequested && state.isOpening;
    if (state.willPlay != willPlay) state = state.copyWith(willPlay: willPlay);
  }

  void _completeTrack() {
    if (state.current == null ||
        state.failure != null ||
        state.isOpening ||
        !_acceptCompletion ||
        !_isCurrentOpen) {
      return;
    }
    _acceptCompletion = false;
    _resetRecovery();
    if (state.current!.seconds < 10 && _listened > Duration.zero) {
      _library.recordHistory(state.current!.id);
    }
    // Playing the last song again is a new occurrence (BR-06).
    _listened = Duration.zero;
    skip(1, natural: true);
  }

  /// Headphones disconnected during a call must not leave the music playing
  /// through the phone when it ends (US-14). The engine itself pauses for a
  /// disconnection only while it plays; a pause here cancels its resumption.
  void _cancelResume() {
    if (state.playing) return;
    _requestPlay(false);
    unawaited(_command(_transport.pause));
  }

  /// Lock screen and headset commands follow the policies of the interface.
  ///
  /// The engine only knows the source it has open. While another one opens, or
  /// after a failure, the coordinator decides what plays.
  void _applySystemCommand(SystemCommand command) {
    if (state.current == null) return;
    switch (command) {
      case SystemCommand.next:
        skip(1);
      case SystemCommand.previous:
        skip(-1);
      case SystemCommand.togglePlay when state.isPlayIntended:
        _requestPlay(false);
        // The engine is paused until the track opens, so it took this as play.
        if (state.isOpening) unawaited(_command(_transport.pause));
      case SystemCommand.togglePlay:
        _applySystemCommand(SystemCommand.play);
      case SystemCommand.pause:
        _requestPlay(false);
      case SystemCommand.play when state.failure != null:
        retry();
      case SystemCommand.play when state.isOpening || _isCurrentOpen:
        _requestPlay(true);
      case SystemCommand.play:
        togglePlay();
    }
  }

  void _transportChanged(
    transport.PlaybackState? previous,
    transport.PlaybackState next,
  ) {
    if (state.current == null ||
        state.isOpening ||
        _activeEntryId != state.currentEntry?.id ||
        next.source != state.currentSource) {
      return;
    }
    if (next.failure case final failure?) {
      if (state.failure == null) {
        unawaited(_handleFailure(failure, ++_generation));
      }
      return;
    }
    // Only an explicit open/retry clears a session failure.
    if (state.failure != null) return;
    if (next.playWhenReady) _acceptCompletion = true;
    if (state.playing != next.playWhenReady) {
      state = state.copyWith(playing: next.playWhenReady);
    }
    if (previous == null) return;
    if (_seekTarget case final target?) {
      // Some files only seek near the target, which a jump also reveals. Jumps
      // are never counted below; shorter seeks wait to pass the target.
      final change = next.position - previous.position;
      if (change.abs() > const Duration(seconds: 2) ||
          next.position >= target) {
        _seekTarget = null;
      }
      return;
    }
    if (previous.playWhenReady && !previous.isOpening && !next.isOpening) {
      final delta = next.position - previous.position;
      if (delta > Duration.zero && delta <= const Duration(seconds: 2)) {
        _resetRecovery();
        final before = _listened;
        _listened += delta;
        if (before < const Duration(seconds: 10) &&
            _listened >= const Duration(seconds: 10)) {
          _library.recordHistory(state.current!.id);
        }
      }
    }
  }

  Future<void> _openSelected({
    required bool play,
    Duration? position,
    bool recordVisit = true,
  }) async {
    final generation = ++_generation;
    final track = state.current;
    final entry = state.currentEntry;
    _activeEntryId = null;
    _acceptCompletion = false;
    _playRequested = play;
    _listened = Duration.zero;
    _seekTarget = null;
    state = state.copyWith(
      isOpening: true,
      playing: false,
      willPlay: play,
      failure: () => null,
      restoredPosition: () => null,
    );
    if (track != null &&
        !ref.read(storageAvailabilityProvider).isAvailable(track)) {
      // Already unavailable selections can be skipped; a new loss of the
      // active volume is paused separately by the availability listener.
      await _handleFailure(AudioEngineFailure.storageUnavailable, generation);
      return;
    }
    final source = track?.source;
    if (source == null) {
      await _handleFailure(AudioEngineFailure.sourceUnavailable, generation);
      return;
    }
    try {
      _bindTransport();
      await _transport.open(source);
      if (!ref.mounted || generation != _generation) return;
      final opened = ref.read(transport.playbackControllerProvider);
      if (opened.failure case final failure?) {
        await _handleFailure(failure, generation);
        return;
      }
      _activeEntryId = entry!.id;
      state = state.copyWith(opened: () => (entryId: entry.id, source: source));
      _library.remember(track!.id);
      if (position != null && position > Duration.zero) {
        _seekTarget = position;
        await _transport.seek(position);
        if (!ref.mounted || generation != _generation) return;
      }
      final ready = ref.read(transport.playbackControllerProvider);
      if (ready.failure case final failure?) {
        await _handleFailure(failure, generation);
        return;
      }
      state = state.copyWith(isOpening: false, playing: ready.playWhenReady);
      // The system may have asked to pause, for example for a call.
      if (_playRequested) await _transport.play();
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(willPlay: false);
      if (ref.read(transport.playbackControllerProvider).failure == null) {
        _recordVisit(entry.id, addPrevious: recordVisit);
      }
    } catch (error, stack) {
      if (ref.mounted && generation == _generation) {
        reportFailure(AudioEngineFailure.operationFailed);
      }
      _report(error, stack);
    }
  }

  /// Source errors traverse queue occurrences once, independently of repeat-one.
  /// Library continuation keeps that traversal's failures and frozen candidates.
  /// Device/output errors stop the session and require an explicit retry.
  Future<void> _handleFailure(
    AudioEngineFailure failure,
    int generation,
  ) async {
    if (!ref.mounted || generation != _generation) return;
    _activeEntryId = null;
    _acceptCompletion = false;
    state = state.copyWith(isOpening: true, playing: false);
    try {
      if (_bound) {
        await _transport.pause();
        if (!ref.mounted || generation != _generation) return;
        final pauseFailure = ref
            .read(transport.playbackControllerProvider)
            .failure;
        if (pauseFailure != null && !pauseFailure.isSourceFailure) {
          failure = pauseFailure;
        }
      } else {
        // Missing metadata can precede engine creation in a large queue.
        // Yield so its bounded traversal never recurses synchronously.
        await Future<void>.value();
      }
      if (!ref.mounted || generation != _generation) return;
      final failedEntry = state.currentEntry;
      _discardContinuationCandidate();
      if (!failure.isSourceFailure) {
        _requestPlay(false);
        state = state.copyWith(isOpening: false, failure: () => failure);
        return;
      }
      _continuation.begin(ref.read(visibleTracksProvider));
      if (failedEntry != null) _failedEntries.add(failedEntry.id);
      state = state.copyWith(skippedCount: state.skippedCount + 1);
      for (var offset = 1; offset < state.entries.length; offset++) {
        final index = state.cursor + offset;
        if (index >= state.entries.length &&
            state.repeat == PlaybackRepeatMode.off) {
          break;
        }
        final candidate = index % state.entries.length;
        if (!_failedEntries.contains(state.entries[candidate].id)) {
          state = state.copyWith(cursor: candidate, failure: () => null);
          unawaited(_openSelected(play: _playRequested));
          return;
        }
      }
      if (_playRequested &&
          state.continueAfterAlbum &&
          _continueFromLibrary(recovering: true)) {
        return;
      }
      state = state.copyWith(isOpening: false, failure: () => failure);
      _requestPlay(false);
    } catch (error, stack) {
      if (ref.mounted && generation == _generation) {
        _requestPlay(false);
        state = state.copyWith(
          isOpening: false,
          failure: () => AudioEngineFailure.operationFailed,
        );
      }
      _report(error, stack);
    }
  }

  Future<void> _command(Future<void> Function() action) async {
    try {
      await action();
    } catch (error, stack) {
      if (ref.mounted) {
        state = state.copyWith(
          playing: false,
          failure: () => AudioEngineFailure.operationFailed,
        );
      }
      _report(error, stack);
    }
  }

  void _report(Object error, StackTrace stack) =>
      reportError(error, stack, 'while coordinating the playback session');

  bool open(Iterable<Track> source, Track selected, {int? selectedIndex}) {
    if (!ref.read(libraryProvider).lookup.containsKey(selected.id)) {
      reportFailure(AudioEngineFailure.sourceUnavailable);
      return false;
    }
    final tracks = source.toList();
    final index =
        selectedIndex ?? tracks.indexWhere((t) => t.id == selected.id);
    if (index < 0 ||
        index >= tracks.length ||
        tracks[index].id != selected.id) {
      reportFailure(AudioEngineFailure.sourceUnavailable);
      return false;
    }
    _discardContinuationCandidate();
    _lastVisitedEntryId = null;
    final entries = tracks
        .map((t) => PlaybackEntry('entry${++_sequence}', t.id))
        .toList();
    _shufflePlanner.discard();
    _resetRecovery();
    _listened = Duration.zero;
    state = state.copyWith(
      skippedCount: 0,
      previousEntryIds: [],
      entries: entries,
      orderedEntries: entries,
      cursor: index,
      playing: false,
      shuffle: false,
      failure: () => null,
    );
    unawaited(_openSelected(play: true));
    return true;
  }

  bool retry() {
    final track = state.current;
    if (track == null || track.source == null) return false;
    if (!ref.read(storageAvailabilityProvider).isAvailable(track)) {
      reportFailure(AudioEngineFailure.storageUnavailable);
      return false;
    }
    _resetRecovery();
    final opened = _bound
        ? ref.read(transport.playbackControllerProvider)
        : null;
    final position =
        state.restoredPosition ??
        (opened != null && opened.source == state.currentSource
            ? opened.position
            : Duration.zero);
    unawaited(_openSelected(play: true, position: position));
    return true;
  }

  void reportFailure(AudioEngineFailure failure) {
    _discardContinuationCandidate();
    _generation++;
    _activeEntryId = null;
    _acceptCompletion = false;
    _requestPlay(false);
    state = state.copyWith(
      playing: false,
      isOpening: false,
      failure: () => failure,
    );
    if (_bound) unawaited(_command(_transport.pause));
  }

  void clear() {
    _discardContinuationCandidate();
    _lastVisitedEntryId = null;
    _generation++;
    _activeEntryId = null;
    _acceptCompletion = false;
    _requestPlay(false);
    _resetRecovery();
    _shufflePlanner.discard();
    _listened = Duration.zero;
    state = state.copyWith(
      entries: [],
      orderedEntries: [],
      previousEntryIds: [],
      isOpening: false,
      skippedCount: 0,
      cursor: -1,
      playing: false,
      shuffle: false,
      failure: () => null,
      restoredPosition: () => null,
      opened: () => null,
    );
    if (_bound) unawaited(_command(_transport.pause));
  }

  void togglePlay() {
    if (state.current == null || state.failure != null) return;
    if (state.isOpening) {
      _requestPlay(!_playRequested);
      return;
    }
    if (!_isCurrentOpen) {
      unawaited(_openSelected(play: true, position: state.restoredPosition));
      return;
    }
    _requestPlay(!state.isPlayIntended);
    unawaited(_command(_playRequested ? _transport.play : _transport.pause));
  }

  void seek(int seconds) {
    if (state.current == null || state.failure != null || state.isOpening) {
      return;
    }
    if (state.restoredPosition != null) {
      state = state.copyWith(
        restoredPosition: () =>
            Duration(seconds: seconds.clamp(0, state.current!.seconds)),
      );
      return;
    }
    final engineDuration = ref
        .read(transport.playbackControllerProvider)
        .duration;
    final duration = engineDuration > Duration.zero
        ? engineDuration.inSeconds
        : state.current!.seconds;
    final target = Duration(seconds: seconds.clamp(0, duration));
    _seekTarget = target;
    unawaited(_command(() => _transport.seek(target)));
  }

  void setContinueAfterAlbum(bool isEnabled) =>
      state = state.copyWith(continueAfterAlbum: isEnabled);

  void selectQueue(int index) {
    if (index < 0 || index >= state.entries.length) return;
    _select(index, playing: true);
  }

  void _select(
    int index, {
    bool? playing,
    bool resetRecovery = true,
    bool recordVisit = true,
  }) {
    if (resetRecovery) _resetRecovery();
    final shouldPlay = playing ?? state.isPlayIntended;
    _listened = Duration.zero;
    state = state.copyWith(cursor: index, playing: false, failure: () => null);
    unawaited(_openSelected(play: shouldPlay, recordVisit: recordVisit));
  }

  void skip(int delta, {bool natural = false, bool restartCurrent = true}) {
    if (state.current == null || !state.canNavigate) return;
    if (!natural &&
        delta < 0 &&
        restartCurrent &&
        (!state.hasPrevious || _position > 3)) {
      seek(0);
      return;
    }
    if (!natural && delta < 0 && state.shuffle) {
      final previousId = state.previousEntryIds.lastOrNull;
      if (previousId == null) return;
      final index = state.entries.indexWhere((entry) => entry.id == previousId);
      state = state.copyWith(
        previousEntryIds: state.previousEntryIds.take(
          state.previousEntryIds.length - 1,
        ),
      );
      if (index >= 0) _select(index, recordVisit: false);
      return;
    }
    if (natural && state.repeat == PlaybackRepeatMode.one) {
      _select(state.cursor, playing: true);
      return;
    }
    var next = state.cursor + delta;
    if (next < 0) return;
    if (next >= state.entries.length) {
      if (state.repeat == PlaybackRepeatMode.queue) {
        if (state.shuffle) _shuffleNextPass();
        next = 0;
      } else if (natural) {
        if (state.continueAfterAlbum && _continueFromLibrary()) return;

        state = state.copyWith(playing: false);
        return;
      } else {
        return;
      }
    }
    _select(next, playing: natural ? true : null);
  }

  bool _continueFromLibrary({bool recovering = false}) {
    if (!recovering) {
      _resetRecovery();
      _continuation.begin(ref.read(visibleTracksProvider));
    }
    final track = _continuation.next(
      originTrackId: state.currentEntry?.trackId,
      queuedTrackIds: state.queue.toSet(),
      isAvailable: ref.read(storageAvailabilityProvider).isAvailable,
    );
    if (track == null) return false;
    final previous = state.currentEntry?.id;
    final previousHistory = state.previousEntryIds;
    final previousVisited = _lastVisitedEntryId;
    final lastPlayed = ref.read(libraryProvider).lastPlayedId;
    enqueue(track);
    _continuationCandidate = (
      entryId: state.entries.last.id,
      trackId: track.id,
      previousEntryId: previous,
      previousVisitedId: previousVisited,
      previousHistory: previousHistory,
      lastPlayedId: lastPlayed,
    );
    _select(state.entries.length - 1, playing: true, resetRecovery: false);
    return true;
  }

  void _recordVisit(String entryId, {required bool addPrevious}) {
    final previous = _lastVisitedEntryId;
    _lastVisitedEntryId = entryId;
    if (addPrevious &&
        previous != null &&
        previous != entryId &&
        state.entries.any((entry) => entry.id == previous)) {
      state = state.copyWith(
        previousEntryIds: [...state.previousEntryIds, previous],
      );
    }
  }

  void _discardContinuationCandidate() {
    final candidate = _continuationCandidate;
    if (candidate == null) return;
    _continuationCandidate = null;
    final entries = state.entries
        .where((entry) => entry.id != candidate.entryId)
        .toList();
    if (entries.length == state.entries.length) return;
    final retainedIds = entries.map((entry) => entry.id).toSet();
    var cursor = entries.indexWhere(
      (entry) => entry.id == candidate.previousEntryId,
    );
    if (cursor < 0) {
      cursor = entries.isEmpty ? -1 : min(state.cursor, entries.length - 1);
    }
    _lastVisitedEntryId = candidate.previousVisitedId;
    state = state.copyWith(
      entries: entries,
      orderedEntries: state.orderedEntries.where(
        (entry) => entry.id != candidate.entryId,
      ),
      cursor: cursor,
      previousEntryIds: candidate.previousHistory.where(retainedIds.contains),
    );
    if (ref.read(libraryProvider).lastPlayedId == candidate.trackId) {
      _library.remember(candidate.lastPlayedId);
    }
  }

  void enqueue(Track track, {bool next = false}) {
    _shufflePlanner.discard();
    final wasEmpty = state.entries.isEmpty;
    if (wasEmpty) _listened = Duration.zero;
    final added = state.withEntry(
      PlaybackEntry('entry${++_sequence}', track.id),
      next: next,
    );
    // The first song opens on the next play, which a seek must not precede.
    state = wasEmpty
        ? added.copyWith(restoredPosition: () => Duration.zero)
        : added;
  }

  void removeQueue(int index) {
    if (index < 0 || index >= state.entries.length) return;
    final isCurrent = index == state.cursor;
    final wasRequested = state.restoredPosition == null;
    final removedIds = {state.entries[index].id};
    state = state.withoutEntries(removedIds);
    _releaseEntries(removedIds, stopsCurrent: isCurrent);
    if (!isCurrent || state.entries.isEmpty) return;
    if (wasRequested) {
      unawaited(_openSelected(play: false));
    } else {
      // Nothing has played yet, so the engine stays asleep.
      state = state.copyWith(restoredPosition: () => Duration.zero);
    }
  }

  /// Tracks leave the library only once a scan confirms their removal (BR-16).
  ///
  /// The state is assigned once because this runs while providers refresh, and
  /// the next source opens on the next play: a scan must not wake the engine.
  void _applyLibrary(Map<String, Track> lookup) {
    final updated = state.copyWith(lookup: lookup);
    final removedIds = {
      for (final entry in state.entries)
        if (!lookup.containsKey(entry.trackId)) entry.id,
    };
    if (removedIds.isEmpty) {
      state = updated;
      return;
    }
    final isCurrentRemoved = removedIds.contains(state.currentEntry?.id);
    final remaining = updated.withoutEntries(removedIds);
    if (isCurrentRemoved && remaining.entries.isNotEmpty) {
      final availability = ref.read(storageAvailabilityProvider);
      final available = remaining.entries.indexWhere(
        (entry) => availability.isAvailable(lookup[entry.trackId]!),
        remaining.cursor,
      );
      state = remaining.copyWith(
        cursor: available < 0 ? null : available,
        restoredPosition: () => Duration.zero,
        opened: () => null,
      );
    } else {
      state = remaining;
    }
    _releaseEntries(removedIds, stopsCurrent: isCurrentRemoved);
  }

  /// Forgets what the coordinator tracked about entries that left the queue.
  void _releaseEntries(Set<String> removedIds, {required bool stopsCurrent}) {
    _shufflePlanner.discard();
    if (removedIds.contains(_lastVisitedEntryId)) _lastVisitedEntryId = null;
    if (!stopsCurrent) return;
    _listened = Duration.zero;
    _seekTarget = null;
    _resetRecovery();
    _requestPlay(false);
    _generation++;
    _activeEntryId = null;
    _acceptCompletion = false;
    if (_bound) unawaited(_command(_transport.pause));
  }

  void moveQueue(int from, int to) {
    if (from < 0 ||
        from >= state.entries.length ||
        to < 0 ||
        to >= state.entries.length ||
        from == to) {
      return;
    }
    _shufflePlanner.discard();
    state = state.withMovedEntry(from, to);
  }

  void toggleShuffle() {
    if (state.entries.isEmpty) {
      state = state.copyWith(shuffle: false, orderedEntries: [], cursor: -1);
      return;
    }
    state = state.shuffle
        ? state.unshuffled()
        : state.shuffled(ref.read(shuffleRandomProvider));
  }

  void _shuffleNextPass() {
    state = state.copyWith(entries: _shufflePlanner.plan(state));
    _shufflePlanner.discard();
  }

  /// Resolves the upcoming page without advancing playback or listening history.
  Track? previewAdjacent(int delta) {
    if (delta != 1 && delta != -1) return null;
    if (state.current == null || state.failure != null) return null;
    if (delta < 0 && state.shuffle) {
      final previous = state.previousEntryIds.lastOrNull;
      final entry = state.entries
          .where((entry) => entry.id == previous)
          .firstOrNull;
      return entry == null ? null : state.lookup[entry.trackId];
    }
    final index = state.cursor + delta;
    if (index >= 0 && index < state.entries.length) {
      return state.lookup[state.entries[index].trackId];
    }
    if (delta > 0 && state.repeat == PlaybackRepeatMode.queue) {
      final entries = state.shuffle
          ? _shufflePlanner.plan(state)
          : state.orderedEntries;
      return entries.isEmpty ? null : state.lookup[entries.first.trackId];
    }
    return null;
  }

  void cycleRepeat() => state = state.copyWith(
    repeat: PlaybackRepeatMode.values[(state.repeat.index + 1) % 3],
  );
}
