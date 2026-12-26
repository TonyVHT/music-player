import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/audio_engine_provider.dart';
import '../../../app/storage_availability_provider.dart';
import '../../../core/audio/audio_engine.dart';
import '../../../core/audio/audio_engine_failure.dart';
import '../../../core/music/music_models.dart';
import '../../library/application/library_controller.dart';
import 'playback_controller.dart' as transport;
import 'playback_state.dart' as transport;

final playbackProvider =
    NotifierProvider<PlaybackSessionController, PlaybackSessionState>(
      PlaybackSessionController.new,
    );
final playbackPositionProvider = Provider<int>((ref) {
  final selected = ref.watch(
    playbackProvider.select((s) => (track: s.current, opening: s.isOpening)),
  );
  if (selected.track == null || selected.opening) return 0;
  final value = ref.watch(transport.playbackControllerProvider);
  return value.isOpening || value.source != selected.track!.source
      ? 0
      : value.position.inSeconds;
});
final playbackDurationProvider = Provider<int>((ref) {
  final selected = ref.watch(
    playbackProvider.select((s) => (track: s.current, opening: s.isOpening)),
  );
  final track = selected.track;
  if (track == null) return 0;
  if (selected.opening) return track.seconds;
  final value = ref.watch(transport.playbackControllerProvider);
  return value.source == track.source && value.duration > Duration.zero
      ? value.duration.inSeconds
      : track.seconds;
});
final shuffleRandomProvider = Provider<Random>((ref) => Random());

class PlaybackSessionState {
  const PlaybackSessionState({
    this.entries = const [],
    this.orderedEntries = const [],
    this.previousEntryIds = const [],
    this.lookup = const {},
    this.cursor = -1,
    this.playing = false,
    this.isOpening = false,
    this.skippedCount = 0,
    this.shuffle = false,
    this.repeat = PlaybackRepeatMode.off,
    this.continueAfterAlbum = true,
    this.failure,
  });
  final List<PlaybackEntry> entries, orderedEntries;
  final List<String> previousEntryIds;
  final Map<String, Track> lookup;
  final int cursor, skippedCount;
  final bool playing, shuffle, continueAfterAlbum, isOpening;
  final PlaybackRepeatMode repeat;
  final AudioEngineFailure? failure;
  PlaybackEntry? get currentEntry =>
      cursor >= 0 && cursor < entries.length ? entries[cursor] : null;
  Track? get current => lookup[currentEntry?.trackId];
  List<String> get queue => List.unmodifiable(entries.map((e) => e.trackId));
  bool get hasPrevious => shuffle ? previousEntryIds.isNotEmpty : cursor > 0;
  bool get canNavigate => failure == null || _isSourceFailure(failure!);
  bool get hasNext =>
      cursor >= 0 &&
      (cursor + 1 < entries.length || repeat == PlaybackRepeatMode.queue);

  PlaybackSessionState copyWith({
    Iterable<PlaybackEntry>? entries,
    Iterable<PlaybackEntry>? orderedEntries,
    Iterable<String>? previousEntryIds,
    Map<String, Track>? lookup,
    int? cursor,
    bool? playing,
    bool? isOpening,
    int? skippedCount,
    bool? shuffle,
    PlaybackRepeatMode? repeat,
    bool? continueAfterAlbum,
    AudioEngineFailure? Function()? failure,
  }) => PlaybackSessionState(
    entries: entries == null ? this.entries : List.unmodifiable(entries),
    orderedEntries: orderedEntries == null
        ? this.orderedEntries
        : List.unmodifiable(orderedEntries),
    previousEntryIds: previousEntryIds == null
        ? this.previousEntryIds
        : List.unmodifiable(previousEntryIds),
    lookup: lookup ?? this.lookup,
    cursor: cursor ?? this.cursor,
    playing: playing ?? this.playing,
    isOpening: isOpening ?? this.isOpening,
    skippedCount: skippedCount ?? this.skippedCount,
    shuffle: shuffle ?? this.shuffle,
    repeat: repeat ?? this.repeat,
    continueAfterAlbum: continueAfterAlbum ?? this.continueAfterAlbum,
    failure: failure == null ? this.failure : failure(),
  );
}

class PlaybackSessionController extends Notifier<PlaybackSessionState> {
  int _sequence = 0;
  int _generation = 0;
  bool _bound = false;
  String? _activeEntryId;
  bool _acceptCompletion = false;
  bool _playRequested = false;
  final _failedEntries = <String>{};
  List<Track>? _recoveryLibrary;
  Iterator<Track>? _libraryCandidates;
  final _attemptedLibraryIds = <String>{};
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
  ({
    List<PlaybackEntry> canonical,
    String? previous,
    List<PlaybackEntry> entries,
  })?
  _nextShuffle;
  int get _position => _bound
      ? ref.read(transport.playbackControllerProvider).position.inSeconds
      : 0;
  LibraryController get _library => ref.read(libraryProvider.notifier);
  transport.PlaybackController get _transport =>
      ref.read(transport.playbackControllerProvider.notifier);

  void _resetRecovery() {
    _failedEntries.clear();
    _recoveryLibrary = null;
    _libraryCandidates = null;
    _attemptedLibraryIds.clear();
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
      state = state.copyWith(lookup: lookup);
    });
    ref.onDispose(() => _generation++);
    return PlaybackSessionState(
      lookup: ref.read(visibleLibraryProvider).lookup,
    );
  }

  void _bindTransport() {
    if (_bound) return;
    _bound = true;
    ref.listen(transport.playbackControllerProvider, _transportChanged);
    final engine = ref.read(audioEngineProvider);
    if (engine case AudioEngineCompletionEvents completionEvents) {
      final subscription = completionEvents.completed.listen(
        (_) {
          if (!ref.mounted ||
              state.current == null ||
              state.failure != null ||
              state.isOpening ||
              !_acceptCompletion ||
              _activeEntryId != state.currentEntry?.id ||
              ref.read(transport.playbackControllerProvider).source !=
                  state.current!.source) {
            return;
          }
          _acceptCompletion = false;
          _resetRecovery();
          if (state.current!.seconds < 10 && _listened > Duration.zero) {
            _library.recordHistory(state.current!.id);
          }
          skip(1, natural: true);
        },
        onError: (Object error, StackTrace stack) {
          _report(error, stack);
        },
      );
      ref.onDispose(
        () => unawaited(
          subscription.cancel().catchError(
            (Object error, StackTrace stack) => _report(error, stack),
          ),
        ),
      );
    }
  }

  void _transportChanged(
    transport.PlaybackState? previous,
    transport.PlaybackState next,
  ) {
    if (state.current == null ||
        state.isOpening ||
        _activeEntryId != state.currentEntry?.id ||
        next.source != state.current!.source) {
      return;
    }
    if (next.failure case final failure?) {
      if (state.failure == null) {
        unawaited(_handleFailure(failure, ++_generation, play: _playRequested));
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
      if ((next.position - target).abs() <= const Duration(seconds: 1)) {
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
      failure: () => null,
    );
    if (track != null &&
        !ref.read(storageAvailabilityProvider).isAvailable(track)) {
      // Already unavailable selections can be skipped; a new loss of the
      // active volume is paused separately by the availability listener.
      await _handleFailure(
        AudioEngineFailure.storageUnavailable,
        generation,
        play: play,
      );
      return;
    }
    final source = track?.source;
    if (source == null) {
      await _handleFailure(
        AudioEngineFailure.sourceUnavailable,
        generation,
        play: play,
      );
      return;
    }
    try {
      _bindTransport();
      await _transport.open(source);
      if (!ref.mounted || generation != _generation) return;
      final opened = ref.read(transport.playbackControllerProvider);
      if (opened.failure case final failure?) {
        await _handleFailure(failure, generation, play: play);
        return;
      }
      _activeEntryId = entry?.id;
      _library.remember(track!.id);
      if (position != null && position > Duration.zero) {
        _seekTarget = position;
        await _transport.seek(position);
        if (!ref.mounted || generation != _generation) return;
      }
      final ready = ref.read(transport.playbackControllerProvider);
      if (ready.failure case final failure?) {
        await _handleFailure(failure, generation, play: play);
        return;
      }
      state = state.copyWith(isOpening: false, playing: ready.playWhenReady);
      if (play) await _transport.play();
      if (!ref.mounted || generation != _generation) return;
      if (ref.read(transport.playbackControllerProvider).failure == null &&
          entry != null) {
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
    int generation, {
    required bool play,
  }) async {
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
        if (pauseFailure != null && !_isSourceFailure(pauseFailure)) {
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
      if (!_isSourceFailure(failure)) {
        _playRequested = false;
        state = state.copyWith(isOpening: false, failure: () => failure);
        return;
      }
      _recoveryLibrary ??= List<Track>.unmodifiable(
        ref.read(visibleTracksProvider),
      );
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
          unawaited(_openSelected(play: play));
          return;
        }
      }
      if (play &&
          state.continueAfterAlbum &&
          _continueFromLibrary(recovering: true)) {
        return;
      }
      state = state.copyWith(isOpening: false, failure: () => failure);
      _playRequested = false;
    } catch (error, stack) {
      if (ref.mounted && generation == _generation) {
        _playRequested = false;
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

  void _report(Object error, StackTrace stack) => FlutterError.reportError(
    FlutterErrorDetails(
      exception: error,
      stack: stack,
      library: 'MusicXFlow',
      context: ErrorDescription('while coordinating the playback session'),
    ),
  );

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
    _nextShuffle = null;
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
    final position = opened != null && opened.source == track.source
        ? opened.position
        : Duration.zero;
    unawaited(_openSelected(play: true, position: position));
    return true;
  }

  bool resumeLast() {
    final track = ref.read(libraryProvider).lastPlayed;
    if (track == null) return false;
    if (state.current?.id == track.id) {
      if (state.failure != null || !_bound) return retry();
      if (_activeEntryId != state.currentEntry?.id) {
        unawaited(_openSelected(play: true));
        return true;
      }
      final transportState = ref.read(transport.playbackControllerProvider);
      if (transportState.source != track.source) return retry();
      if (!state.playing) {
        _playRequested = true;
        unawaited(_command(_transport.play));
      }
      return true;
    }
    return open(
      ref
          .read(libraryProvider)
          .tracks
          .where((item) => item.albumId == track.albumId),
      track,
    );
  }

  void reportFailure(AudioEngineFailure failure) {
    _discardContinuationCandidate();
    _generation++;
    _activeEntryId = null;
    _acceptCompletion = false;
    _playRequested = false;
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
    _playRequested = false;
    _resetRecovery();
    _nextShuffle = null;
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
    );
    if (_bound) unawaited(_command(_transport.pause));
  }

  void togglePlay() {
    if (state.current == null || state.failure != null || state.isOpening) {
      return;
    }
    if (!_bound ||
        _activeEntryId != state.currentEntry?.id ||
        ref.read(transport.playbackControllerProvider).source !=
            state.current!.source) {
      unawaited(_openSelected(play: true));
      return;
    }
    _playRequested = !state.playing;
    unawaited(_command(_playRequested ? _transport.play : _transport.pause));
  }

  void seek(int value) {
    if (state.current == null || state.failure != null || state.isOpening) {
      return;
    }
    final engineDuration = ref
        .read(transport.playbackControllerProvider)
        .duration;
    final duration = engineDuration > Duration.zero
        ? engineDuration.inSeconds
        : state.current!.seconds;
    final target = Duration(seconds: value.clamp(0, duration));
    _seekTarget = target;
    unawaited(_command(() => _transport.seek(target)));
  }

  void setContinueAfterAlbum(bool value) =>
      state = state.copyWith(continueAfterAlbum: value);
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
    final shouldPlay =
        playing ?? (state.isOpening ? _playRequested : state.playing);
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
      _recoveryLibrary = List.unmodifiable(ref.read(visibleTracksProvider));
    }
    final tracks = _recoveryLibrary ?? const <Track>[];
    if (tracks.isEmpty) return false;
    if (_libraryCandidates == null) {
      final origin = tracks.indexWhere(
        (track) => track.id == state.currentEntry?.trackId,
      );
      _libraryCandidates = [
        for (var offset = 1; offset <= tracks.length; offset++)
          tracks[(origin + offset) % tracks.length],
      ].iterator;
    }
    final candidates = _libraryCandidates!;
    final queued = state.queue.toSet();
    final availability = ref.read(storageAvailabilityProvider);
    while (candidates.moveNext()) {
      final track = candidates.current;
      if (queued.contains(track.id) ||
          !_attemptedLibraryIds.add(track.id) ||
          !availability.isAvailable(track)) {
        continue;
      }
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
    return false;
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
    _nextShuffle = null;
    final entry = PlaybackEntry('entry${++_sequence}', track.id);
    final entries = [...state.entries];
    final ordered = [...state.orderedEntries];
    final currentId = state.currentEntry?.id;
    entries.insert(
      next && currentId != null ? state.cursor + 1 : entries.length,
      entry,
    );
    final canonicalIndex = ordered.indexWhere((e) => e.id == currentId);
    ordered.insert(
      next && canonicalIndex >= 0 ? canonicalIndex + 1 : ordered.length,
      entry,
    );
    final wasEmpty = state.entries.isEmpty;
    if (wasEmpty) {
      _listened = Duration.zero;
    }
    state = state.copyWith(
      entries: entries,
      orderedEntries: ordered,
      cursor: wasEmpty ? 0 : null,
      playing: wasEmpty ? false : null,
    );
  }

  void removeQueue(int index) {
    if (index < 0 || index >= state.entries.length) return;
    _nextShuffle = null;
    final entries = [...state.entries];
    final removed = entries.removeAt(index);
    if (_lastVisitedEntryId == removed.id) _lastVisitedEntryId = null;
    final ordered = state.orderedEntries.where((e) => e.id != removed.id);
    final currentRemoved = index == state.cursor;
    var cursor = state.cursor - (index < state.cursor ? 1 : 0);
    cursor = min(cursor, entries.length - 1);
    if (currentRemoved || entries.isEmpty) {
      _listened = Duration.zero;
      _seekTarget = null;
      _resetRecovery();
      _playRequested = false;
      _generation++;
      _activeEntryId = null;
      _acceptCompletion = false;
      if (_bound) unawaited(_command(_transport.pause));
    }
    state = state.copyWith(
      entries: entries,
      orderedEntries: ordered,
      cursor: cursor,
      previousEntryIds: state.previousEntryIds.where((id) => id != removed.id),
      playing: currentRemoved || entries.isEmpty ? false : null,
      shuffle: entries.isEmpty ? false : null,
      isOpening: currentRemoved || entries.isEmpty ? false : null,
      failure: currentRemoved || entries.isEmpty ? () => null : null,
      skippedCount: entries.isEmpty ? 0 : null,
    );
    if (currentRemoved && entries.isNotEmpty) {
      unawaited(_openSelected(play: false));
    }
  }

  void moveQueue(int from, int to) {
    if (from < 0 ||
        from >= state.entries.length ||
        to < 0 ||
        to >= state.entries.length ||
        from == to) {
      return;
    }
    final current = state.currentEntry?.id;
    final target = state.entries[to].id;
    _nextShuffle = null;
    final entries = [...state.entries];
    final moved = entries.removeAt(from);
    entries.insert(to, moved);
    final ordered = [...state.orderedEntries]
      ..removeWhere((e) => e.id == moved.id);
    final anchor = ordered.indexWhere((e) => e.id == target);
    ordered.insert(anchor + (to > from ? 1 : 0), moved);
    state = state.copyWith(
      entries: entries,
      orderedEntries: ordered,
      cursor: entries.indexWhere((e) => e.id == current),
    );
  }

  void toggleShuffle() {
    if (state.entries.isEmpty) {
      state = state.copyWith(shuffle: false, orderedEntries: [], cursor: -1);
      return;
    }
    final current = state.currentEntry?.id;
    if (state.shuffle) {
      state = state.copyWith(
        entries: state.orderedEntries,
        shuffle: false,
        cursor: state.orderedEntries.indexWhere((e) => e.id == current),
      );
    } else {
      final entries = [...state.entries];
      final upcoming = entries.sublist(state.cursor + 1)
        ..shuffle(ref.read(shuffleRandomProvider));
      entries.replaceRange(state.cursor + 1, entries.length, upcoming);
      state = state.copyWith(entries: entries, shuffle: true);
    }
  }

  void _shuffleNextPass() {
    final entries = _plannedShufflePass();
    _nextShuffle = null;
    state = state.copyWith(entries: entries);
  }

  /// Resolves the upcoming page without advancing playback or listening history.
  /// A shuffled wrap is planned once so its preview and eventual playback agree.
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
          ? _plannedShufflePass()
          : state.orderedEntries;
      return entries.isEmpty ? null : state.lookup[entries.first.trackId];
    }
    return null;
  }

  List<PlaybackEntry> _plannedShufflePass() {
    final previousTrackId = state.currentEntry?.trackId;
    final planned = _nextShuffle;
    if (planned != null &&
        identical(planned.canonical, state.orderedEntries) &&
        planned.previous == previousTrackId) {
      return planned.entries;
    }
    final entries = [...state.orderedEntries]
      ..shuffle(ref.read(shuffleRandomProvider));
    if (entries.isNotEmpty && entries.first.trackId == previousTrackId) {
      final alternative = entries.indexWhere(
        (entry) => entry.trackId != previousTrackId,
      );
      if (alternative >= 0) {
        final first = entries.first;
        entries[0] = entries[alternative];
        entries[alternative] = first;
      }
    }
    final result = List<PlaybackEntry>.unmodifiable(entries);
    _nextShuffle = (
      canonical: state.orderedEntries,
      previous: previousTrackId,
      entries: result,
    );
    return result;
  }

  void cycleRepeat() => state = state.copyWith(
    repeat: PlaybackRepeatMode.values[(state.repeat.index + 1) % 3],
  );
}

bool _isSourceFailure(AudioEngineFailure failure) => switch (failure) {
  AudioEngineFailure.sourceUnavailable ||
  AudioEngineFailure.storageUnavailable ||
  AudioEngineFailure.unsupportedSource ||
  AudioEngineFailure.unsupportedFormat => true,
  _ => false,
};
