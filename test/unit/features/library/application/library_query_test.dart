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
}
