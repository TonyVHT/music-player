import '../../../core/music/music_models.dart';

/// The queue, modes, and position that survive a restart (BR-17).
class SavedPlaybackSession {
  const SavedPlaybackSession({
    this.entries = const [],
    this.orderedEntries = const [],
    this.previousEntryIds = const [],
    this.cursor = -1,
    this.position = Duration.zero,
    this.shuffle = false,
    this.repeat = PlaybackRepeatMode.off,
    this.continueAfterAlbum = true,
    this.lastPlayedId = '',
  });

  /// The same occurrences in playing order and in the order without shuffle.
  final List<PlaybackEntry> entries, orderedEntries;
  final List<String> previousEntryIds;
  final int cursor;
  final Duration position;
  final bool shuffle, continueAfterAlbum;
  final PlaybackRepeatMode repeat;
  final String lastPlayedId;

  /// Lists are immutable, so they are compared by instance.
  @override
  bool operator ==(Object other) =>
      other is SavedPlaybackSession &&
      identical(entries, other.entries) &&
      identical(orderedEntries, other.orderedEntries) &&
      identical(previousEntryIds, other.previousEntryIds) &&
      cursor == other.cursor &&
      position == other.position &&
      shuffle == other.shuffle &&
      repeat == other.repeat &&
      continueAfterAlbum == other.continueAfterAlbum &&
      lastPlayedId == other.lastPlayedId;

  @override
  int get hashCode => Object.hash(
    identityHashCode(entries),
    identityHashCode(orderedEntries),
    identityHashCode(previousEntryIds),
    cursor,
    position,
    shuffle,
    repeat,
    continueAfterAlbum,
    lastPlayedId,
  );
}

abstract interface class PlaybackSessionRepository {
  /// Occurrence IDs are only stable within one run, so loading assigns new ones.
  Future<SavedPlaybackSession> load();

  /// Atomically stores [next]. The queue is rewritten only when its lists are
  /// not the instances in [previous], which keeps position checkpoints cheap.
  Future<void> save(
    SavedPlaybackSession next, {
    required SavedPlaybackSession previous,
  });
}
