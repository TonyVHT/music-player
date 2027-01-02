import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/equalizer/application/equalizer_controller.dart';
import '../features/equalizer/domain/equalizer_repository.dart';
import '../features/library/application/library_controller.dart';
import '../features/library/domain/cover_images.dart';
import '../features/library/domain/library_repository.dart';
import '../features/library/domain/track_scan_repository.dart';
import '../features/playback/application/playback_progress.dart';
import '../features/playback/application/playback_session_controller.dart';
import '../features/playback/domain/playback_session_repository.dart';
import 'error_reporting.dart';
import 'preferences.dart';

typedef AppRepositories = ({
  LibraryRepository library,
  CoverImageRepository coverImages,
  TrackScanRepository trackScan,
  PlaybackSessionRepository playback,
  EqualizerRepository equalizer,
  PreferencesRepository preferences,
});

/// Supplied by bootstrap. Without repositories the session is not stored.
final repositoriesProvider = Provider<AppRepositories?>((ref) => null);

final persistenceProvider =
    NotifierProvider<PersistenceController, PersistenceStatus>(
      PersistenceController.new,
    );

enum PersistenceStatus {
  loading,
  ready,

  /// The saved data could not be read, so nothing is written over it.
  loadFailed,

  /// The newest changes are only in memory; the next save includes them.
  saveFailed,
}

/// Restores the saved state at startup, then stores each later change.
///
/// Controllers stay synchronous and unaware of storage. The interface waits
/// for [PersistenceStatus.loading] to end, so restoring never replaces changes
/// made by the Listener.
class PersistenceController extends Notifier<PersistenceStatus> {
  List<_Saver<Object>> _savers = const [];

  @override
  PersistenceStatus build() {
    final repositories = ref.watch(repositoriesProvider);
    if (repositories == null) return PersistenceStatus.ready;
    unawaited(_restore(repositories));
    return PersistenceStatus.loading;
  }

  Future<void> _restore(AppRepositories repositories) async {
    try {
      final (tracks, collections, session, equalizer, preferences) = await (
        repositories.library.loadTracks(),
        repositories.library.loadCollections(),
        repositories.playback.load(),
        repositories.equalizer.load(),
        // Read again: bootstrap falls back to the defaults if it cannot.
        repositories.preferences.load(),
      ).wait;
      if (!ref.mounted) return;
      ref
          .read(libraryProvider.notifier)
          .restore(tracks, collections, lastPlayedId: session.lastPlayedId);
      ref.read(playbackProvider.notifier).restore(session);
      if (equalizer != null) {
        ref.read(equalizerProvider.notifier).restore(equalizer);
      }
      ref.read(preferencesProvider.notifier).restore(preferences);
      _saveChanges(repositories);
      state = PersistenceStatus.ready;
    } catch (error, stack) {
      reportError(error, stack, 'while loading the saved state');
      if (ref.mounted) state = PersistenceStatus.loadFailed;
    }
  }

  void _saveChanges(AppRepositories repositories) {
    final library = _Saver(
      ref.read(libraryProvider).collections,
      (next, previous) =>
          repositories.library.saveCollections(next, previous: previous),
      _saved,
    );
    final playback = _Saver(
      _session(),
      (next, previous) => repositories.playback.save(next, previous: previous),
      _saved,
    );
    final equalizer = _Saver(
      ref.read(equalizerProvider),
      (next, previous) => repositories.equalizer.save(next, previous: previous),
      _saved,
    );
    final preferences = _Saver(
      ref.read(preferencesProvider),
      (next, _) => repositories.preferences.save(next),
      _saved,
    );
    _savers = [library, playback, equalizer, preferences];

    void saveSession() {
      // An occurrence is committed once it has opened (BR-17).
      if (!ref.read(playbackProvider).isOpening) playback.save(_session());
    }

    ref
      ..listen(libraryProvider, (_, next) {
        library.save(next.collections);
        saveSession();
      })
      ..listen(playbackProvider, (_, _) => saveSession())
      ..listen(playbackPositionProvider, (_, _) => saveSession())
      ..listen(equalizerProvider, (_, next) => equalizer.save(next))
      ..listen(preferencesProvider, (_, next) => preferences.save(next));
  }

  SavedPlaybackSession _session() {
    final session = ref.read(playbackProvider);
    return SavedPlaybackSession(
      entries: session.entries,
      orderedEntries: session.orderedEntries,
      previousEntryIds: session.previousEntryIds,
      cursor: session.cursor,
      position: Duration(seconds: ref.read(playbackPositionProvider)),
      shuffle: session.shuffle,
      repeat: session.repeat,
      continueAfterAlbum: session.continueAfterAlbum,
      lastPlayedId: ref.read(libraryProvider).lastPlayedId,
    );
  }

  /// Stores the changes left behind, for example once there is free space.
  void retry() {
    for (final saver in _savers) {
      saver.retry();
    }
  }

  void _saved(Object? error, StackTrace? stack) {
    if (error != null) reportError(error, stack, 'while saving changes');
    if (!ref.mounted) return;
    final failed = _savers.where((saver) => saver.hasFailed);
    // Storage works again, so changes left behind by other savers can follow.
    if (error == null) {
      for (final saver in failed) {
        saver.retry();
      }
    }
    state = failed.isEmpty
        ? PersistenceStatus.ready
        : PersistenceStatus.saveFailed;
  }
}

/// Runs one write at a time and skips values replaced while it was running.
class _Saver<T extends Object> {
  _Saver(this._stored, this._write, this._onResult);

  final Future<void> Function(T next, T previous) _write;
  final void Function(Object? error, StackTrace? stack) _onResult;
  T _stored;
  T? _pending;
  T? _failed;
  bool _isWriting = false;

  bool get hasFailed => _failed != null;

  void save(T next) {
    _pending = next;
    if (!_isWriting) unawaited(_writePending());
  }

  /// A write in progress already carries a newer value than the failed one.
  void retry() {
    if (_isWriting) return;
    if (_failed case final failed?) save(failed);
  }

  Future<void> _writePending() async {
    _isWriting = true;
    for (var next = _pending; next != null; next = _pending) {
      _pending = null;
      if (next == _stored && !hasFailed) continue;
      try {
        if (next != _stored) await _write(next, _stored);
        _stored = next;
        _failed = null;
        _onResult(null, null);
      } catch (error, stack) {
        _failed = next;
        _onResult(error, stack);
      }
    }
    _isWriting = false;
  }
}
