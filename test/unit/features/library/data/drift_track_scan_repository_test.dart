import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/audio/audio_probe.dart';
import 'package:musixflow/core/database/app_database.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/library/data/repositories/drift_library_repository.dart';
import 'package:musixflow/features/library/data/repositories/drift_track_scan_repository.dart';
import 'package:musixflow/features/library/domain/library_repository.dart';
import 'package:musixflow/features/library/domain/music_source.dart';
import 'package:musixflow/features/library/domain/track_scan_repository.dart';

import '../../../../support/database_fixture.dart';
import '../../../../support/fake_audio_probe.dart';
import '../../../../support/fake_music_source.dart';

const _phone = 'external_primary', _card = '1234-abcd';
const _alac = AudioFormat(codec: 'alac', container: 'mov,mp4');

void main() {
  late AppDatabase database;
  late DriftTrackScanRepository scans;
  late DriftLibraryRepository library;
  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    scans = DriftTrackScanRepository(database);
    library = DriftLibraryRepository(database);
  });
  tearDown(() => database.close());

  Future<TrackScanSummary> scan(
    Map<String, List<DiscoveredTrack>> files, {
    String version = 'v1',
    bool confirmsRemovals = true,
    Set<int> unreadable = const {},
  }) async {
    await scans.begin();
    for (final MapEntry(key: volume, value: tracks) in files.entries) {
      await scans.stage(volume, tracks, {
        for (final track in tracks)
          if (!unreadable.contains(track.mediaId)) track.filePath: _alac,
      });
    }
    return scans.commit([
      for (final volume in files.keys)
        ScannedVolume(
          id: volume,
          indexVersion: version,
          confirmsRemovals: confirmsRemovals,
        ),
    ]);
  }

  Future<Map<String, String>> idsByTitle() async => {
    for (final track in await library.loadTracks()) track.title: track.id,
  };

  test('new files are stored with their tags, oldest first', () async {
    final summary = await scan({
      _phone: [
        discovered(1, title: 'New', addedAtSeconds: 20),
        discovered(2, title: 'Old', addedAtSeconds: 10, trackNumber: 4),
      ],
    });

    expect((summary.added, summary.removed), (2, 0));
    final tracks = await library.loadTracks();
    expect(tracks.map((track) => track.title), ['Old', 'New']);
    final old = tracks.first;
    expect(old.source, discovered(2).source);
    expect(old.storageVolumeId, _phone);
    expect((old.trackNumber, old.seconds), (4, 60));
  });

  test('changed tags and names keep the track and its references', () async {
    await scan({
      _phone: [discovered(1), discovered(2)],
    });
    final before = await idsByTitle();
    final favorites = LibraryCollections(favorites: {before['Song 1']!});
    await library.saveCollections(
      favorites,
      previous: const LibraryCollections(),
    );

    final summary = await scan({
      _phone: [
        discovered(1, title: 'Renamed', path: 'Music/other.mp3'),
        discovered(2),
      ],
    });

    expect((summary.added, summary.removed), (0, 0));
    expect(await idsByTitle(), {
      'Renamed': before['Song 1'],
      'Song 2': before['Song 2'],
    });
    expect((await library.loadCollections()).favorites, favorites.favorites);
  });

  test('an unreadable file is skipped until it can be read', () async {
    final files = {
      _phone: [discovered(1), discovered(2)],
    };
    final first = await scan(files, unreadable: {2});
    expect((first.added, first.skipped), (1, 1));
    expect((await idsByTitle()).keys, {'Song 1'});

    final second = await scan(files);
    expect((second.added, second.skipped), (1, 0));
    expect((await idsByTitle()).keys, {'Song 1', 'Song 2'});
  });

  test('a stored track that becomes unreadable keeps its references', () async {
    await scan({
      _phone: [discovered(1)],
    });
    final ids = await idsByTitle();
    final damaged = [discovered(1, revision: '2')];

    final summary = await scan({_phone: damaged}, unreadable: {1});

    expect((summary.added, summary.removed, summary.skipped), (0, 0, 0));
    expect(await idsByTitle(), ids);
    // Every scan checks it again.
    expect(await scans.knownFormats(_phone, damaged), isEmpty);
  });

  test('a format is known while its file stays the same', () async {
    await scan({
      _phone: [discovered(1), discovered(2), discovered(3)],
      _card: [discovered(4)],
    });

    final known = await scans.knownFormats(_phone, [
      discovered(1),
      discovered(2, revision: '2'),
      discovered(3, path: 'Music/renamed.mp3'),
      discovered(4),
    ]);

    expect(known.keys, {'Music/1.mp3'});
    final format = known.values.single;
    expect((format.codec, format.container), (_alac.codec, _alac.container));
  });

  test('a confirmed removal cleans every reference', () async {
    await scan({
      _phone: [discovered(1), discovered(2)],
    });
    final ids = await idsByTitle();
    final both = [ids['Song 1']!, ids['Song 2']!];
    await library.saveCollections(
      LibraryCollections(
        playlists: [Playlist('p', 'Mix', both)],
        favorites: both.toSet(),
        history: both,
      ),
      previous: const LibraryCollections(),
    );

    final summary = await scan({
      _phone: [discovered(2)],
    });

    expect(summary.removed, 1);
    final collections = await library.loadCollections();
    expect(collections.playlists.single.trackIds, [ids['Song 2']]);
    expect(collections.favorites, {ids['Song 2']});
    expect(collections.history, [ids['Song 2']]);
  });

  test('a file that returns after its removal is a new track', () async {
    await scan({
      _phone: [discovered(1)],
    });
    final before = await idsByTitle();
    await scan({_phone: []});
    await scan({
      _phone: [discovered(1)],
    });

    expect((await idsByTitle())['Song 1'], isNot(before['Song 1']));
  });

  test('volumes outside the scan and imported copies stay', () async {
    await scan({
      _phone: [discovered(1, title: 'Phone')],
      _card: [discovered(1, title: 'Card')],
    });
    await storeTracks(database, const [
      Track('', 'Imported', '', '', '', 40, 0, imported: true),
    ]);

    final summary = await scan({_phone: []});

    expect(summary.removed, 1);
    expect((await idsByTitle()).keys, {'Card', 'Imported'});
  });

  test('an incomplete index adds files but removes none', () async {
    await scan({
      _phone: [discovered(1)],
    });
    final summary = await scan({
      _phone: [discovered(2)],
    }, confirmsRemovals: false);

    expect((summary.added, summary.removed), (1, 0));
    expect((await idsByTitle()).keys, {'Song 1', 'Song 2'});
  });

  group('after the system rebuilds its index', () {
    setUp(
      () => scan({
        _phone: [
          discovered(1, title: 'A', path: 'Music/a.mp3'),
          discovered(2, title: 'B', path: 'Music/b.mp3'),
          discovered(3, title: 'C', path: 'Music/c.mp3'),
        ],
      }),
    );

    test('files keep their track although their media IDs moved', () async {
      final before = await idsByTitle();
      final summary = await scan({
        _phone: [
          discovered(2, title: 'A', path: 'Music/a.mp3'),
          discovered(1, title: 'B', path: 'Music/b.mp3'),
          discovered(3, title: 'D', path: 'Music/d.mp3'),
        ],
      }, version: 'v2');

      expect((summary.added, summary.removed), (1, 1));
      final after = await idsByTitle();
      expect(after['A'], before['A']);
      expect(after['B'], before['B']);
      expect(after.keys, isNot(contains('C')));
      expect(before.values, isNot(contains(after['D'])));

      // The new media IDs identify the files from now on.
      await scan({
        _phone: [
          discovered(2, title: 'A2', path: 'Music/a2.mp3'),
          discovered(1, title: 'B', path: 'Music/b.mp3'),
        ],
      }, version: 'v2');
      expect((await idsByTitle())['A2'], before['A']);
    });

    test('an incomplete one leaves the volume untouched', () async {
      final before = await idsByTitle();
      final summary = await scan(
        {
          _phone: [discovered(1, title: 'C', path: 'Music/c.mp3')],
        },
        version: 'v2',
        confirmsRemovals: false,
      );

      expect((summary.added, summary.removed), (0, 0));
      expect(await idsByTitle(), before);
    });
  });

  test('an interrupted scan leaves nothing for the next one', () async {
    await scans.begin();
    await scans.stage(
      _phone,
      [discovered(9, title: 'Abandoned')],
      const {'Music/9.mp3': mp3Format},
    );

    await scan({
      _phone: [discovered(1)],
    });

    expect((await idsByTitle()).keys, {'Song 1'});
  });
}
