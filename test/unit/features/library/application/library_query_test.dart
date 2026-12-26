import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/features/library/application/library_query.dart';

import '../../../../support/library_fixture.dart';

void main() {
  test('query matches normalized title, artist and album but not genre', () {
    expect(
      matchingLibraryTracks(
        sampleTracks,
        'orbita',
        LibrarySort.title,
      ).map((t) => t.id),
      ['t4'],
    );
    expect(
      matchingLibraryTracks(
        sampleTracks,
        'mar de fondo',
        LibrarySort.title,
      ).map((t) => t.id),
      ['t1', 't2'],
    );
    expect(
      matchingLibraryTracks(
        sampleTracks,
        'horizonte',
        LibrarySort.title,
      ).map((t) => t.id),
      ['t1', 't2'],
    );
    expect(
      matchingLibraryTracks(sampleTracks, 'Electronic', LibrarySort.title),
      isEmpty,
    );
  });

  test('explicit sorts order by title, artist or latest addition', () {
    expect(
      matchingLibraryTracks(
        sampleTracks.take(3),
        '',
        LibrarySort.title,
      ).map((t) => t.id),
      ['t1', 't3', 't2'],
    );
    expect(
      matchingLibraryTracks(
        sampleTracks.take(3),
        '',
        LibrarySort.artist,
      ).first.id,
      't3',
    );
    expect(
      matchingLibraryTracks(
        sampleTracks.take(3),
        '',
        LibrarySort.recentlyAdded,
      ).map((t) => t.id),
      ['t3', 't2', 't1'],
    );
  });
}
