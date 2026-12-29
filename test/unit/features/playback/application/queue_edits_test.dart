import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/playback/application/playback_session_state.dart';
import 'package:musixflow/features/playback/application/queue_edits.dart';

void main() {
  const entries = [
    PlaybackEntry('a', '1'),
    PlaybackEntry('b', '2'),
    PlaybackEntry('c', '3'),
    PlaybackEntry('d', '4'),
  ];
  PlaybackSessionState session(int cursor) => PlaybackSessionState(
    entries: entries,
    orderedEntries: entries.reversed.toList(),
    previousEntryIds: const ['a', 'b'],
    cursor: cursor,
    playing: true,
    shuffle: true,
  );
  List<String> ids(Iterable<PlaybackEntry> entries) => [
    for (final entry in entries) entry.id,
  ];

  test('removing other occurrences keeps the current one playing', () {
    final next = session(2).withoutEntries({'a', 'd'});

    expect(ids(next.entries), ['b', 'c']);
    expect(ids(next.orderedEntries), ['c', 'b']);
    expect(next.previousEntryIds, ['b']);
    expect(next.currentEntry?.id, 'c');
    expect((next.playing, next.shuffle), (true, true));
  });

  test('removing several around the current one selects what follows', () {
    final next = session(1).withoutEntries({'a', 'b', 'c'});
    expect(next.currentEntry?.id, 'd');
    expect(next.playing, isFalse);

    expect(session(3).withoutEntries({'d'}).currentEntry?.id, 'c');
  });

  test('removing everything leaves an empty, unshuffled queue', () {
    final next = session(1).withoutEntries({'a', 'b', 'c', 'd'});
    expect((next.cursor, next.playing, next.shuffle), (-1, false, false));
    expect(next.previousEntryIds, isEmpty);
  });
}
