import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/database/app_database.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/playback/data/repositories/drift_playback_session_repository.dart';
import 'package:musixflow/features/playback/domain/playback_session_repository.dart';

import '../../../../support/database_fixture.dart';
import '../../../../support/library_fixture.dart';

const _empty = SavedPlaybackSession();

void main() {
  late AppDatabase database;
  late DriftPlaybackSessionRepository repository;
  late List<String> ids;
  late List<PlaybackEntry> ordered;
  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftPlaybackSessionRepository(database);
    ids = await storeTracks(database, sampleTracks);
    ordered = [
      for (final (index, id) in [ids[0], ids[1], ids[0], ids[2]].indexed)
        PlaybackEntry('e$index', id),
    ];
  });
  tearDown(() => database.close());

  SavedPlaybackSession shuffled({int cursor = 1}) => SavedPlaybackSession(
    entries: [ordered[2], ordered[1], ordered[3], ordered[0]],
    orderedEntries: ordered,
    previousEntryIds: const ['e2', 'e0', 'e2'],
    cursor: cursor,
    position: const Duration(milliseconds: 61500),
    shuffle: true,
    repeat: PlaybackRepeatMode.queue,
    continueAfterAlbum: false,
    lastPlayedId: ids[1],
  );

  test('the first launch has an empty session with default modes', () async {
    expect(await repository.load(), _empty);
  });

  test('queue, order, history, modes, and position survive', () async {
    await repository.save(shuffled(), previous: _empty);

    final loaded = await repository.load();

    expect(loaded.entries.map((e) => e.trackId), [
      ids[0],
      ids[1],
      ids[2],
      ids[0],
    ]);
    // Duplicates stay distinct occurrences shared by both orders.
    expect(loaded.orderedEntries, [
      loaded.entries[3],
      loaded.entries[1],
      loaded.entries[0],
      loaded.entries[2],
    ]);
    expect(loaded.previousEntryIds, [
      loaded.entries[0].id,
      loaded.entries[3].id,
      loaded.entries[0].id,
    ]);
    expect(loaded.cursor, 1);
    expect(loaded.position, const Duration(milliseconds: 61500));
    expect(loaded.shuffle, isTrue);
    expect(loaded.repeat, PlaybackRepeatMode.queue);
    expect(loaded.continueAfterAlbum, isFalse);
    expect(loaded.lastPlayedId, ids[1]);
  });

  test(
    'a checkpoint updates the position without touching the queue',
    () async {
      final first = shuffled();
      await repository.save(first, previous: _empty);
      // Would break the checkpoint if it rewrote the queue.
      await database.customStatement(
        'CREATE TRIGGER frozen BEFORE DELETE ON queue_entries '
        "BEGIN SELECT RAISE(ABORT, 'queue rewritten'); END",
      );

      await repository.save(
        SavedPlaybackSession(
          entries: first.entries,
          orderedEntries: first.orderedEntries,
          previousEntryIds: first.previousEntryIds,
          cursor: 2,
          position: const Duration(seconds: 9),
        ),
        previous: first,
      );

      final loaded = await repository.load();
      expect(loaded.cursor, 2);
      expect(loaded.position, const Duration(seconds: 9));
      expect(loaded.previousEntryIds, hasLength(3));
    },
  );

  test('clearing the queue keeps the modes', () async {
    final first = shuffled();
    await repository.save(first, previous: _empty);

    await repository.save(
      const SavedPlaybackSession(repeat: PlaybackRepeatMode.one),
      previous: first,
    );

    final loaded = await repository.load();
    expect(loaded.entries, isEmpty);
    expect(loaded.cursor, -1);
    expect(loaded.repeat, PlaybackRepeatMode.one);
  });

  for (final (name, removed, cursor, current, position) in [
    ('another track keeps the position', 2, 1, 1, 61500),
    ('the current track selects the next at zero', 1, 1, 2, 0),
    ('the last current track selects the one before', 0, 3, 2, 0),
  ]) {
    test('removing $name', () async {
      await repository.save(shuffled(cursor: cursor), previous: _empty);

      await removeTrack(database, ids[removed]);
      final loaded = await repository.load();

      expect(loaded.entries[loaded.cursor].trackId, ids[current]);
      expect(loaded.position.inMilliseconds, position);
      expect(loaded.orderedEntries.toSet(), loaded.entries.toSet());
      expect(
        loaded.entries.map((e) => e.id),
        containsAll(loaded.previousEntryIds.toSet()),
      );
    });
  }

  test('a queue with removed tracks can be saved again', () async {
    await repository.save(shuffled(), previous: _empty);
    await removeTrack(database, ids[0]);
    final restored = await repository.load();
    final current = restored.entries.last;

    // The queue is the same, so only the cursor and the history are written.
    await repository.save(
      SavedPlaybackSession(
        entries: restored.entries,
        orderedEntries: restored.orderedEntries,
        previousEntryIds: [restored.entries.first.id],
        cursor: restored.entries.length - 1,
        position: const Duration(seconds: 9),
      ),
      previous: restored,
    );

    final loaded = await repository.load();
    expect(loaded.entries.map((e) => e.trackId), [ids[1], ids[2]]);
    expect(loaded.entries[loaded.cursor].trackId, current.trackId);
    expect(loaded.position, const Duration(seconds: 9));
    expect(loaded.previousEntryIds, [loaded.entries.first.id]);
  });

  test('removing every track leaves an empty queue', () async {
    await repository.save(shuffled(), previous: _empty);

    for (final id in ids) {
      await removeTrack(database, id);
    }
    final loaded = await repository.load();

    expect(loaded.entries, isEmpty);
    expect(loaded.cursor, -1);
    expect(loaded.shuffle, isFalse);
    expect(loaded.lastPlayedId, isEmpty);
  });

  test('sessions with other queue instances are different', () {
    final first = shuffled();
    expect(first, isNot(shuffled()));
    expect(first.hashCode, first.hashCode);
  });
}
