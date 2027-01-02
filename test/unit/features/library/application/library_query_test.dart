import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/library/application/library_query.dart';
import 'package:musixflow/features/library/application/track_search.dart';

import '../../../../support/library_fixture.dart';

List<Track> _matching(Iterable<Track> tracks, String query, LibrarySort sort) {
  final search = TrackSearch()
    ..update(sortedLibraryTracks(tracks.toList(), sort), query);
  addTearDown(search.dispose);
  return search.results;
}

void main() {
  test('query matches normalized title, artist and album but not genre', () {
    expect(
      _matching(sampleTracks, 'orbita', LibrarySort.title).map((t) => t.id),
      ['t4'],
    );
    expect(
      _matching(
        sampleTracks,
        'mar de fondo',
        LibrarySort.title,
      ).map((t) => t.id),
      ['t1', 't2'],
    );
    expect(
      _matching(sampleTracks, 'horizonte', LibrarySort.title).map((t) => t.id),
      ['t1', 't2'],
    );
    expect(_matching(sampleTracks, 'Electronic', LibrarySort.title), isEmpty);
  });

  test('explicit sorts order by title, artist or latest addition', () {
    expect(
      _matching(sampleTracks.take(3), '', LibrarySort.title).map((t) => t.id),
      ['t1', 't3', 't2'],
    );
    expect(
      _matching(sampleTracks.take(3), '', LibrarySort.artist).first.id,
      't3',
    );
    expect(
      _matching(
        sampleTracks.take(3),
        '',
        LibrarySort.recentlyAdded,
      ).map((t) => t.id),
      ['t3', 't2', 't1'],
    );
  });

  test('albums follow the alphabet, and equal names the library', () {
    Track of(String id, String album, String artist) =>
        Track(id, id, artist, album, '', 60, 0);
    final albums = groupAlbums([
      of('1', 'Zorro', 'A'),
      of('2', 'Álbum', 'B'),
      of('3', 'beta', 'C'),
      of('4', 'Album', 'D'),
    ]).values;
    expect(
      sortedByName(albums, (album) => album.name).map((album) => album.name),
      ['Álbum', 'Album', 'beta', 'Zorro'],
    );
  });

  test('an accent does not send a song or an artist to the end', () {
    final tracks = [
      const Track('1', 'Zorro', 'Zoé', '', '', 60, 0),
      const Track('2', 'Ángel', 'Ángeles Azules', '', '', 60, 0),
      const Track('3', 'Bailar', 'Belanova', '', '', 60, 0),
    ];
    for (final sort in [LibrarySort.title, LibrarySort.artist]) {
      expect(sortedLibraryTracks(tracks, sort).map((track) => track.id), [
        '2',
        '3',
        '1',
      ], reason: '$sort');
    }
  });
}
