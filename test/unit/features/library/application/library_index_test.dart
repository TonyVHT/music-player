import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/library/application/library_index.dart';
import 'package:musixflow/features/library/application/library_query.dart';

const _tracks = [
  Track('a', 'Same', 'Ana', 'One', 'Rock', 60, 0),
  Track('b', 'same', 'Leo', 'Two', 'Jazz', 60, 0),
  Track('c', 'First', 'Ana', 'Two', 'Rock', 60, 0),
];

void main() {
  test('groups and selections keep library order and skip unknown IDs', () {
    final index = LibraryIndex(_tracks);

    expect(index.artists['Ana']!.map((t) => t.id), ['a', 'c']);
    expect(index.genres.keys, ['Rock', 'Jazz']);
    expect(index.inLibraryOrder({'c', 'missing', 'a'}).map((t) => t.id), [
      'a',
      'c',
    ]);
    expect(index.inLibraryOrder(const []), isEmpty);
  });

  test('sorting is cached and ties keep library order', () {
    final index = LibraryIndex(_tracks);

    final sorted = index.sortedBy(LibrarySort.title);
    expect(sorted.map((t) => t.id), ['c', 'a', 'b']);
    expect(index.sortedBy(LibrarySort.title), same(sorted));
  });

  test('state copies share the index until the tracks change', () {
    final state = LibraryState(tracks: _tracks);

    expect(state.copyWith(favorites: ['a']).index, same(state.index));
    expect(
      state.copyWith(tracks: _tracks.take(1)).index,
      isNot(same(state.index)),
    );
  });
}
