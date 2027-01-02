import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/database/app_database.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/equalizer/data/repositories/drift_equalizer_repository.dart';
import 'package:musixflow/features/equalizer/domain/equalizer_state.dart';
import 'package:musixflow/features/library/data/repositories/drift_library_repository.dart';
import 'package:musixflow/features/library/data/repositories/drift_track_scan_repository.dart';
import 'package:musixflow/features/library/domain/library_repository.dart';
import 'package:musixflow/features/library/domain/track_scan_repository.dart';

import '../../../support/fake_audio_probe.dart';
import '../../../support/fake_music_source.dart';
import '../../../support/generated_schemas/schema.dart';

void main() {
  test('version 4 keeps its playlists and lets them be favorites', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final stored = await verifier.schemaAt(4);
    stored.rawDatabase
      ..execute(
        'INSERT INTO tracks '
        '(id, title, artist, album, genre, duration_seconds) '
        "VALUES (7, 'Song', 'Artist', 'Album', 'Rock', 60)",
      )
      ..execute(
        'INSERT INTO playlists '
        '(id, position, name, name_key, cover_design, cover_color) '
        "VALUES ('p', 0, 'Trip', 'trip', 'bars', 'teal')",
      )
      ..execute("INSERT INTO playlist_tracks VALUES ('p', 0, 7)");

    final database = AppDatabase(stored.newConnection());
    addTearDown(database.close);
    await verifier.migrateAndValidate(
      database,
      5,
      options: const ValidationOptions(validateDropped: true),
    );

    final repository = DriftLibraryRepository(database);
    final collections = await repository.loadCollections();
    final playlist = collections.playlists.single;
    expect(playlist.name, 'Trip');
    expect(playlist.trackIds, ['7']);
    expect(
      playlist.cover,
      const DesignedCover(CoverDesign.bars, CoverColor.teal),
    );
    expect(playlist.isFavorite, isFalse);

    await repository.saveCollections(
      LibraryCollections(playlists: [playlist.copyWith(isFavorite: true)]),
      previous: collections,
    );
    final saved = (await repository.loadCollections()).playlists.single;
    expect(saved.isFavorite, isTrue);
    expect(saved.trackIds, ['7']);
  });

  test('version 3 keeps its songs, whose formats are still unknown', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final stored = await verifier.schemaAt(3);
    stored.rawDatabase
      ..execute(
        'INSERT INTO tracks (id, title, artist, album, genre, '
        'duration_seconds, storage_volume_id, media_id, file_path) '
        "VALUES (7, 'Song 1', 'Artist', 'Album', '', 60, 'phone', 1, "
        "'Music/1.mp3')",
      )
      ..execute("INSERT INTO media_volumes VALUES ('phone', 'v1')")
      ..execute('INSERT INTO favorite_tracks VALUES (7)');

    final database = AppDatabase(stored.newConnection());
    addTearDown(database.close);
    await verifier.migrateAndValidate(
      database,
      5,
      options: const ValidationOptions(validateDropped: true),
    );

    final scans = DriftTrackScanRepository(database);
    final files = [discovered(1)];
    expect(await scans.knownFormats('phone', files), isEmpty);
    await scans.stage('phone', files, const {'Music/1.mp3': mp3Format});
    final summary = await scans.commit(const [
      ScannedVolume(id: 'phone', indexVersion: 'v1', confirmsRemovals: true),
    ]);

    expect((summary.added, summary.removed), (0, 0));
    expect(await scans.knownFormats('phone', files), hasLength(1));
    final library = DriftLibraryRepository(database);
    expect((await library.loadTracks()).single.id, '7');
    expect((await library.loadCollections()).favorites, {'7'});
  });

  test('version 2 keeps the equalizer and gains tuned bands', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final stored = await verifier.schemaAt(2);
    const gains = '[1.5,0,0,0,0,0,0,0,0,-3]';
    stored.rawDatabase
      ..execute(
        "INSERT INTO equalizer VALUES (1, 1, '$gains', 0, -2.5, 'preset1')",
      )
      ..execute(
        'INSERT INTO equalizer_presets '
        "VALUES ('preset1', 0, 'Mine', 'mine', '$gains', 1, 0)",
      );

    final database = AppDatabase(stored.newConnection());
    addTearDown(database.close);
    await verifier.migrateAndValidate(
      database,
      5,
      options: const ValidationOptions(validateDropped: true),
    );

    final state = (await DriftEqualizerRepository(database).load())!;
    final bands = standardBandsWith([1.5, 0, 0, 0, 0, 0, 0, 0, 0, -3]);
    expect(state.eqEnabled, isTrue);
    expect(state.bands, bands);
    expect(state.manualPreamp, -2.5);
    expect(state.presets.single.name, 'Mine');
    expect(state.presets.single.bands, bands);
  });

  test('version 1 keeps its data and gains chosen covers', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final stored = await verifier.schemaAt(1);
    stored.rawDatabase
      ..execute(
        'INSERT INTO tracks '
        '(id, title, artist, album, genre, duration_seconds) '
        "VALUES (7, 'Song', 'Artist', 'Album', 'Rock', 60)",
      )
      ..execute(
        'INSERT INTO playlists (id, position, name, name_key) '
        "VALUES ('p', 0, 'Trip', 'trip')",
      )
      ..execute('INSERT INTO playlist_tracks VALUES (\'p\', 0, 7)')
      ..execute("INSERT INTO favorite_albums VALUES ('album', 'artist')");

    final database = AppDatabase(stored.newConnection());
    addTearDown(database.close);
    await verifier.migrateAndValidate(
      database,
      5,
      options: const ValidationOptions(validateDropped: true),
    );

    final repository = DriftLibraryRepository(database);
    final collections = await repository.loadCollections();
    expect((await repository.loadTracks()).single.title, 'Song');
    expect(collections.playlists.single.name, 'Trip');
    expect(collections.playlists.single.trackIds, ['7']);
    expect(collections.playlists.single.cover, isNull);
    expect(collections.favoriteAlbums, hasLength(1));
    expect(collections.albumCovers, isEmpty);

    const cover = DesignedCover(CoverDesign.bars, CoverColor.teal);
    await repository.saveCollections(
      LibraryCollections(
        playlists: [collections.playlists.single.copyWith(cover: () => cover)],
        favorites: collections.favorites,
        favoriteAlbums: collections.favoriteAlbums,
        history: collections.history,
        albumHistory: collections.albumHistory,
      ),
      previous: collections,
    );
    expect((await repository.loadCollections()).playlists.single.cover, cover);
  });
}
