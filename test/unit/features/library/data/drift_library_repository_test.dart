import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/database/app_database.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/library/data/repositories/drift_cover_image_repository.dart';
import 'package:musixflow/features/library/data/repositories/drift_library_repository.dart';
import 'package:musixflow/features/library/domain/library_repository.dart';

import '../../../../support/database_fixture.dart';
import '../../../../support/library_fixture.dart';

void main() {
  late AppDatabase database;
  late DriftLibraryRepository repository;
  late List<String> ids;
  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftLibraryRepository(database);
    ids = await storeTracks(database, sampleTracks);
  });
  tearDown(() => database.close());

  Future<LibraryCollections> save(
    LibraryCollections next, [
    LibraryCollections previous = const LibraryCollections(),
  ]) async {
    await repository.saveCollections(next, previous: previous);
    return repository.loadCollections();
  }

  test('tracks keep their metadata and source', () async {
    const partial = Track('', 'Demo', '', '', '', 5, 2);
    final external = Track(
      '',
      'Corazón',
      'Ñandú',
      'Álbum',
      'Pop',
      61,
      3,
      source: Uri.parse('content://media/external/audio/media/7'),
      albumArtist: 'Varios',
      storageVolumeId: 'card',
      imported: true,
    );
    await storeTracks(database, [partial, external]);

    final tracks = await repository.loadTracks();

    expect(tracks, hasLength(ids.length + 2));
    final [first, second] = tracks.sublist(ids.length);
    expect(first.source, null);
    expect(first.albumId, (name: null, artist: null));
    expect(second.title, external.title);
    expect(second.albumId, external.albumId);
    expect(second.source, external.source);
    expect(second.storageVolumeId, 'card');
    expect(second.imported, isTrue);
    expect(second.addedOrder, greaterThan(first.addedOrder));
  });

  test('every collection survives a reload in order', () async {
    final loaded = await save(
      LibraryCollections(
        playlists: [
          Playlist('b', 'Viaje', [ids[2], ids[0], ids[2]]),
          Playlist('a', 'Café', const []),
        ],
        favorites: {ids[1], ids[3]},
        favoriteAlbums: {
          (name: 'horizonte', artist: 'mar de fondo'),
          (name: null, artist: null),
        },
        history: [ids[4], ids[1]],
        albumHistory: const [
          (name: 'z', artist: null),
          (name: 'a', artist: 'b'),
        ],
      ),
    );

    expect(loaded.playlists.map((p) => (p.id, p.name)), [
      ('b', 'Viaje'),
      ('a', 'Café'),
    ]);
    expect(loaded.playlists.first.trackIds, [ids[2], ids[0], ids[2]]);
    expect(
      loaded.playlists.first.entries.map((e) => e.id).toSet(),
      hasLength(3),
    );
    expect(loaded.favorites, {ids[1], ids[3]});
    expect(loaded.favoriteAlbums, {
      (name: 'horizonte', artist: 'mar de fondo'),
      (name: null, artist: null),
    });
    expect(loaded.history, [ids[4], ids[1]]);
    expect(loaded.albumHistory, const [
      (name: 'z', artist: null),
      (name: 'a', artist: 'b'),
    ]);
  });

  test('edits, reordering, and deletions replace what was saved', () async {
    final first = LibraryCollections(
      playlists: [
        Playlist('a', 'One', [ids[0], ids[1]]),
        Playlist('b', 'Two', [ids[2]]),
        Playlist('c', 'Three', [ids[3]]),
      ],
      favorites: {ids[0], ids[1]},
      favoriteAlbums: const {(name: 'x', artist: 'y')},
      history: [ids[0]],
      albumHistory: const [(name: 'x', artist: 'y')],
    );
    await save(first);

    final loaded = await save(
      LibraryCollections(
        playlists: [
          first.playlists[2],
          Playlist('a', 'One', [ids[1], ids[0], ids[4]]),
        ],
        favorites: {ids[1], ids[2]},
        history: [ids[5], ids[0]],
      ),
      first,
    );

    expect(loaded.playlists.map((p) => p.id), ['c', 'a']);
    expect(loaded.playlists.last.trackIds, [ids[1], ids[0], ids[4]]);
    expect(loaded.favorites, {ids[1], ids[2]});
    expect(loaded.favoriteAlbums, isEmpty);
    expect(loaded.history, [ids[5], ids[0]]);
    expect(loaded.albumHistory, isEmpty);
  });

  test('chosen covers survive, and only unused images are deleted', () async {
    final images = DriftCoverImageRepository(database);
    final [albumImage, playlistImage, unused] = [
      for (var byte = 1; byte <= 3; byte++)
        await images.add(Uint8List.fromList([byte])),
    ];
    const album = (name: 'album', artist: null);
    const other = (name: 'other', artist: 'artist');
    const design = DesignedCover(CoverDesign.dots, CoverColor.pink);
    final first = LibraryCollections(
      playlists: [Playlist('p', 'Mix', ids, cover: ImageCover(playlistImage))],
      albumCovers: {album: ImageCover(albumImage), other: design},
    );
    await repository.saveCollections(
      first,
      previous: const LibraryCollections(),
    );

    final loaded = await repository.loadCollections();
    expect(loaded.playlists.single.cover, ImageCover(playlistImage));
    expect(loaded.albumCovers, first.albumCovers);
    expect(await images.load(albumImage), [1]);
    expect(await images.load(playlistImage), [2]);
    expect(await images.load(unused), isNull);

    await repository.saveCollections(
      LibraryCollections(
        playlists: [loaded.playlists.single.copyWith(cover: () => null)],
        albumCovers: const {other: design},
      ),
      previous: loaded,
    );
    final cleared = await repository.loadCollections();
    expect(cleared.playlists.single.cover, isNull);
    expect(cleared.playlists.single.trackIds, ids);
    expect(cleared.albumCovers, {other: design});
    expect(await images.load(albumImage), isNull);
  });

  test('one save can swap names without breaking uniqueness', () async {
    final first = LibraryCollections(
      playlists: [
        Playlist('a', 'One', [ids[0]]),
        Playlist('b', 'Two', [ids[1]]),
      ],
    );
    await save(first);

    final loaded = await save(
      LibraryCollections(
        playlists: [
          Playlist('a', 'Two', [ids[0]]),
          Playlist('b', 'One', [ids[1]]),
        ],
      ),
      first,
    );

    expect(loaded.playlists.map((p) => p.name), ['Two', 'One']);
    expect(loaded.playlists.map((p) => p.trackIds.single), ids.take(2));
  });

  test('a rejected save leaves every earlier value in place', () async {
    final first = LibraryCollections(
      playlists: [
        Playlist('a', 'Café', [ids[0]]),
      ],
      favorites: {ids[0]},
    );
    await save(first);

    await expectLater(
      repository.saveCollections(
        LibraryCollections(
          playlists: [
            Playlist('a', 'Café', [ids[1]]),
            Playlist('b', 'CAFÉ', const []),
          ],
          favorites: {ids[1]},
        ),
        previous: first,
      ),
      throwsA(isA<Exception>()),
    );

    final loaded = await repository.loadCollections();
    expect(loaded.playlists.single.trackIds, [ids[0]]);
    expect(loaded.favorites, {ids[0]});
  });

  test('removing a track cleans its references and keeps the order', () async {
    final collections = LibraryCollections(
      playlists: [
        Playlist('a', 'One', [ids[0], ids[1], ids[0], ids[2]]),
      ],
      favorites: {ids[0], ids[1]},
      history: [ids[0], ids[2]],
    );
    await save(collections);

    await removeTrack(database, ids[0]);
    final loaded = await repository.loadCollections();

    expect(loaded.playlists.single.trackIds, [ids[1], ids[2]]);
    expect(loaded.favorites, {ids[1]});
    expect(loaded.history, [ids[2]]);
  });

  test('a full playlist is stored whole', () async {
    final loaded = await save(
      LibraryCollections(
        playlists: [
          Playlist('a', 'Full', [
            for (var i = 0; i < maxPlaylistTracks; i++) ids[i % ids.length],
          ]),
        ],
      ),
    );

    expect(loaded.playlists.single.trackIds, hasLength(maxPlaylistTracks));
    expect(loaded.playlists.single.trackIds.last, ids[9999 % ids.length]);
  });

  test('collections are equal only when they share every instance', () {
    final playlists = [Playlist('a', 'One', const [])];
    final first = LibraryCollections(playlists: playlists);

    expect(first, LibraryCollections(playlists: playlists));
    expect(first.hashCode, LibraryCollections(playlists: playlists).hashCode);
    expect(first, isNot(LibraryCollections(playlists: [...playlists])));
  });
}
