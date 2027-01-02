import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/features/library/application/library_controller.dart';

import '../../../../support/library_fixture.dart';

void main() {
  late ProviderContainer container;
  late LibraryController library;
  setUp(() {
    container = ProviderContainer(
      overrides: [libraryTracksProvider.overrideWithValue(sampleTracks)],
    );
    library = container.read(libraryProvider.notifier);
  });
  tearDown(() => container.dispose());

  test('the real application starts with an empty library and no history', () {
    final empty = ProviderContainer();
    addTearDown(empty.dispose);
    expect(empty.read(visibleTracksProvider), isEmpty);
    expect(empty.read(libraryProvider).playlists, isEmpty);
    expect(empty.read(libraryProvider).history, isEmpty);
    expect(empty.read(libraryProvider).lastPlayed, isNull);
  });

  test('metadata updates retain the immutable track list and lookup', () {
    final before = container.read(libraryProvider);
    library.remember('t1');
    final remembered = container.read(libraryProvider);
    library.remember('t1');
    expect(identical(container.read(libraryProvider), remembered), isTrue);
    library.recordHistory('t1');
    final after = container.read(libraryProvider);
    expect(after.lastPlayed, sampleTracks.first);
    expect(identical(after.tracks, before.tracks), isTrue);
    expect(identical(after.lookup, before.lookup), isTrue);
    expect(() => after.history.add('t2'), throwsUnsupportedError);
    expect(() => after.lookup.clear(), throwsUnsupportedError);
    expect(() => after.tracks.clear(), throwsUnsupportedError);
  });

  test('history retains 50 distinct tracks with most recent first', () {
    for (var i = 0; i < 60; i++) {
      library.recordHistory('track$i');
    }
    library.recordHistory('track15');
    final history = container.read(libraryProvider).history;
    expect(history, hasLength(50));
    expect(history.first, 'track15');
    expect(history.toSet(), hasLength(50));
    expect(history, isNot(contains('track9')));
  });

  test('track and album favorites are independent and reversible', () {
    library.toggleFavorite('t1');
    library.toggleAlbumFavorite(sampleTracks.first.albumId);
    expect(container.read(libraryProvider).favorites, {'t1'});
    expect(container.read(libraryProvider).favoriteAlbums, {
      sampleTracks.first.albumId,
    });
    library.toggleFavorite('t1');
    library.toggleAlbumFavorite(sampleTracks.first.albumId);
    expect(container.read(libraryProvider).favorites, isEmpty);
    expect(container.read(libraryProvider).favoriteAlbums, isEmpty);
  });

  test('a favorite playlist stays one after other changes', () {
    bool isFavorite() =>
        container.read(libraryProvider).playlists.single.isFavorite;
    final id = library.createPlaylist('Mix');
    expect(isFavorite(), isFalse);
    library
      ..togglePlaylistFavorite(id)
      ..addTracks(id, [sampleTracks.first.id, sampleTracks.last.id])
      ..renamePlaylist(id, 'Fiesta')
      ..replaceTracks([sampleTracks.first]);
    expect(isFavorite(), isTrue);
    library.togglePlaylistFavorite(id);
    expect(isFavorite(), isFalse);
  });

  test(
    'playlist capacity is atomic and duplicate occurrences keep identity',
    () {
      final id = library.createPlaylist('Duplicates');
      expect(
        library.addTracks(id, List.filled(maxPlaylistTracks - 1, 't1')),
        isTrue,
      );
      final before = container.read(libraryProvider);
      expect(library.addTracks(id, ['t2', 't3']), isFalse);
      expect(identical(container.read(libraryProvider), before), isTrue);
      expect(library.addTracks(id, ['t2']), isTrue);
      var playlist = container.read(libraryProvider).playlists.single;
      expect(
        playlist.entries.map((e) => e.id).toSet(),
        hasLength(maxPlaylistTracks),
      );
      final first = playlist.entries.first;
      library.renamePlaylist(id, 'Renamed');
      library.movePlaylistTrack(id, 0, maxPlaylistTracks - 1);
      playlist = container.read(libraryProvider).playlists.single;
      expect(playlist.name, 'Renamed');
      expect(playlist.entries.last.id, first.id);
      library.removePlaylistTrack(id, maxPlaylistTracks - 1);
      expect(
        container.read(libraryProvider).playlists.single.entries,
        hasLength(maxPlaylistTracks - 1),
      );
      expect(container.read(libraryProvider).tracks, sampleTracks);
    },
  );

  test(
    'invalid moves preserve playlists and deleting one retains the other',
    () {
      final id = library.createPlaylist('First');
      final other = library.createPlaylist('Second');
      library.addTracks(id, ['t1', 't2']);
      for (final move in [(-1, 0), (0, -1), (2, 0), (0, 2)]) {
        library.movePlaylistTrack(id, move.$1, move.$2);
      }
      expect(container.read(libraryProvider).playlists.first.trackIds, [
        't1',
        't2',
      ]);
      library.renamePlaylist(id, 'Changed');
      expect(container.read(libraryProvider).playlists.last.name, 'Second');
      library.deletePlaylist(id);
      expect(container.read(libraryProvider).playlists.single.id, other);
    },
  );

  test('search ignores case, edge whitespace and composed accents', () {
    expect(searchable('  ÓRBITA  '), 'orbita');
    expect(searchable('O\u0301rbita'), 'orbita');
    expect(searchable('Canción, pingüino y niño'), 'cancion, pinguino y nino');
  });
}
