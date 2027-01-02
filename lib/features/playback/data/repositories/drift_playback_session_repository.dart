import 'dart:convert';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/track_ids.dart';
import '../../../../core/music/music_models.dart';
import '../../domain/playback_session_repository.dart';

class DriftPlaybackSessionRepository implements PlaybackSessionRepository {
  DriftPlaybackSessionRepository(this._database);
  final AppDatabase _database;

  /// Whether the stored positions differ from the list indexes that saving
  /// uses. The next save then writes the whole queue: loading writes nothing,
  /// so that it works without free space.
  bool _hasGaps = false;

  @override
  Future<SavedPlaybackSession> load() => _database.transaction(() async {
    final row = await _database
        .select(_database.playbackSession)
        .getSingleOrNull();
    if (row == null) return const SavedPlaybackSession();
    final rows = await _database.allQueueEntries().get();
    final visits = await _database.allQueueVisits().get();
    // Entries of removed tracks leave gaps in the stored positions.
    final entries = {
      for (final entry in rows)
        entry.position: PlaybackEntry(
          'restored${entry.position}',
          '${entry.trackId}',
        ),
    };
    final ordered = [...rows]
      ..sort((a, b) => a.canonicalPosition.compareTo(b.canonicalPosition));
    var cursor = rows.indexWhere((e) => e.position >= row.queuePosition);
    if (cursor < 0) cursor = rows.length - 1;
    final currentRetained = entries.containsKey(row.queuePosition);
    final session = SavedPlaybackSession(
      entries: List.unmodifiable(entries.values),
      orderedEntries: List.unmodifiable([
        for (final entry in ordered) entries[entry.position]!,
      ]),
      previousEntryIds: List.unmodifiable([
        for (final visit in visits) entries[visit.queuePosition]!.id,
      ]),
      cursor: cursor,
      position: currentRetained
          ? Duration(milliseconds: row.elapsedMilliseconds)
          : Duration.zero,
      shuffle: row.shuffle && rows.isNotEmpty,
      repeat: PlaybackRepeatMode.values.byName(row.repeatMode),
      continueAfterAlbum: row.continueAfterAlbum,
      lastPlayedId: '${row.lastPlayedTrackId ?? ''}',
    );
    _hasGaps = rows.isNotEmpty && rows.last.position != rows.length - 1;
    return session;
  });

  @override
  Future<void> save(
    SavedPlaybackSession next, {
    required SavedPlaybackSession previous,
  }) async {
    await _database.transaction(() => _write(next, previous));
    _hasGaps = false;
  }

  Future<void> _write(
    SavedPlaybackSession next,
    SavedPlaybackSession previous,
  ) async {
    final queueChanged =
        _hasGaps ||
        !identical(next.entries, previous.entries) ||
        !identical(next.orderedEntries, previous.orderedEntries);
    if (queueChanged ||
        !identical(next.previousEntryIds, previous.previousEntryIds)) {
      await _database.delete(_database.queueVisits).go();
      if (queueChanged) await _replaceQueue(next);
      if (next.previousEntryIds.isNotEmpty) {
        final positions = {
          for (final (position, entry) in next.entries.indexed)
            entry.id: position,
        };
        await _database.insertQueueVisits(
          jsonEncode([for (final id in next.previousEntryIds) positions[id]]),
        );
      }
    }
    await _database
        .into(_database.playbackSession)
        .insertOnConflictUpdate(
          PlaybackSessionRow(
            id: 1,
            queuePosition: next.cursor,
            elapsedMilliseconds: next.position.inMilliseconds,
            shuffle: next.shuffle,
            repeatMode: next.repeat.name,
            continueAfterAlbum: next.continueAfterAlbum,
            lastPlayedTrackId: next.lastPlayedId.isEmpty
                ? null
                : trackRowId(next.lastPlayedId),
          ),
        );
  }

  Future<void> _replaceQueue(SavedPlaybackSession session) async {
    final canonicalPositions = {
      for (final (position, entry) in session.orderedEntries.indexed)
        entry.id: position,
    };
    await _database.delete(_database.queueEntries).go();
    await _database.insertQueueEntries(
      jsonEncode([
        for (final entry in session.entries)
          [trackRowId(entry.trackId), canonicalPositions[entry.id]],
      ]),
    );
  }
}
