import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/app/artwork_provider.dart';
import 'package:musixflow/app/audio_engine_provider.dart';
import 'package:musixflow/app/bootstrap.dart';
import 'package:musixflow/app/persistence.dart';
import 'package:musixflow/app/storage_availability_provider.dart';
import 'package:musixflow/core/audio/audio_engine_failure.dart';
import 'package:musixflow/core/database/app_database.dart';
import 'package:musixflow/core/music/cover.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/library/application/library_scan_controller.dart';
import 'package:musixflow/features/library/domain/music_source.dart';
import 'package:musixflow/features/playback/application/playback_progress.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';

import '../../../../support/fake_audio_probe.dart';
import '../../../../support/fake_music_source.dart';
import '../../../../support/interface_harness.dart';

const _phone = 'external_primary';

void main() {
  late AppDatabase database;
  late AppRepositories repositories;
  late FakeMusicSource source;
  late InterfaceAudioEngine engine;
  late FakeAudioProbe probe;
  var engineCount = 0;
  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repositories = driftRepositories(database);
    probe = FakeAudioProbe();
    source = FakeMusicSource(
      files: {
        _phone: [
          discovered(1, album: 'One'),
          discovered(2, album: 'Two'),
          discovered(3, album: 'Three'),
        ],
      },
    );
  });
  tearDown(() async {
    // Saves run in the background and need the database until they finish.
    await pumpEventQueue();
    await database.close();
  });

  Future<ProviderContainer> launch() async {
    final container = ProviderContainer(
      overrides: [
        audioEngineFactoryProvider.overrideWithValue(() {
          engineCount++;
          return engine = InterfaceAudioEngine();
        }),
        repositoriesProvider.overrideWithValue(repositories),
        musicSourceProvider.overrideWithValue(source),
        audioProbeFactoryProvider.overrideWithValue(() => probe),
      ],
    );
    addTearDown(container.dispose);
    container.listen(persistenceProvider, (_, _) {}, fireImmediately: true);
    while (container.read(persistenceProvider) == PersistenceStatus.loading) {
      await pumpEventQueue();
    }
    return container;
  }

  LibraryScanStatus status(ProviderContainer container) =>
      container.read(libraryScanProvider).status;

  test('a first scan asks for access and fills the library', () async {
    source
      ..access = MusicAccess.denied
      ..accessAfterRequest = MusicAccess.granted;
    final container = await launch();
    final counts = <int>[];
    container.listen(
      libraryScanProvider,
      (_, scan) => counts.add(scan.foundCount),
    );

    await container.read(libraryScanProvider.notifier).start();

    expect(source.requestCount, 1);
    expect(status(container), LibraryScanStatus.finished);
    expect(container.read(libraryScanProvider).summary!.added, 3);
    expect(counts, containsAllInOrder([0, 2, 3]));
    expect(container.read(libraryProvider).tracks, hasLength(3));
    // Covers read before the scan may be outdated.
    expect(container.read(artworkRevisionProvider), 1);
  });

  test('unsupported files are reported, and a rescan skips the rest', () async {
    probe.unreadable.add(discovered(2).source);
    final container = await launch();
    final controller = container.read(libraryScanProvider.notifier);

    await controller.start();
    final summary = container.read(libraryScanProvider).summary!;
    expect((summary.added, summary.skipped), (2, 1));
    expect(container.read(libraryProvider).tracks, hasLength(2));
    expect(probe.disposeCount, LibraryScanController.probeCount);

    probe.probed.clear();
    await controller.start();
    expect(probe.probed, [discovered(2).source]);
    expect(probe.disposeCount, 2 * LibraryScanController.probeCount);
  });

  test('a failing engine changes nothing and is released', () async {
    final errors = <FlutterErrorDetails>[];
    final original = FlutterError.onError;
    FlutterError.onError = errors.add;
    addTearDown(() => FlutterError.onError = original);
    probe.onProbe = () => throw AudioEngineFailure.operationFailed;
    final container = await launch();

    await container.read(libraryScanProvider.notifier).start();

    expect(status(container), LibraryScanStatus.failed);
    expect(errors, hasLength(1));
    expect(probe.disposeCount, LibraryScanController.probeCount);
    expect(container.read(libraryProvider).tracks, isEmpty);
  });

  test('denied access is explained and resumes once it is granted', () async {
    source.access = MusicAccess.blocked;
    final container = await launch();
    final controller = container.read(libraryScanProvider.notifier);

    await controller.start();
    expect(status(container), LibraryScanStatus.accessBlocked);
    expect(source.pageCount, 0);
    await controller.openAccessSettings();
    expect(source.settingsCount, 1);

    await controller.refreshAccess();
    expect(status(container), LibraryScanStatus.accessBlocked);

    source.access = MusicAccess.granted;
    await controller.refreshAccess();
    expect(status(container), LibraryScanStatus.finished);
  });

  test('revoked access marks songs unavailable and keeps them', () async {
    final container = await launch();
    final controller = container.read(libraryScanProvider.notifier);
    await controller.start();
    final track = container.read(libraryProvider).tracks.first;
    bool isAvailable() =>
        container.read(storageAvailabilityProvider).isAvailable(track);
    expect(isAvailable(), isTrue);

    source.access = MusicAccess.denied;
    await controller.refreshAccess();

    expect(isAvailable(), isFalse);
    expect(container.read(libraryProvider).tracks, hasLength(3));
    // Checking again does not start a scan nobody asked for.
    source.access = MusicAccess.granted;
    final pageCount = source.pageCount;
    await controller.refreshAccess();
    expect(isAvailable(), isTrue);
    expect(source.pageCount, pageCount);
  });

  test('a removed current track gives way to the next one, paused', () async {
    final container = await launch();
    final controller = container.read(libraryScanProvider.notifier);
    await controller.start();
    const cover = DesignedCover(CoverDesign.bars, CoverColor.blue);
    final library = container.read(libraryProvider.notifier);
    final [first, second, third] = container.read(libraryProvider).tracks;
    final playlist = library.createPlaylist('Mix');
    library
      ..addTracks(playlist, [second.id, third.id, second.id])
      ..toggleFavorite(second.id)
      ..toggleAlbumFavorite(second.albumId)
      ..toggleAlbumFavorite(third.albumId)
      ..setAlbumCover(second.albumId, cover)
      ..setAlbumCover(third.albumId, cover)
      ..setPlaylistCover(playlist, cover)
      ..recordHistory(second.id);
    container.read(playbackProvider.notifier).open([
      first,
      second,
      third,
    ], second);
    await pumpEventQueue();
    expect(container.read(playbackProvider).playing, isTrue);

    source.files[_phone]!.removeWhere((track) => track.mediaId == 2);
    await controller.start();
    await pumpEventQueue();

    final session = container.read(playbackProvider);
    expect(session.current?.id, third.id);
    expect(session.playing, isFalse);
    expect(session.queue, [first.id, third.id]);
    expect(container.read(playbackPositionProvider), 0);
    final state = container.read(libraryProvider);
    expect(state.playlists.single.trackIds, [third.id]);
    expect(state.favorites, isEmpty);
    expect(state.favoriteAlbums, {third.albumId});
    expect(state.albumCovers, {third.albumId: cover});
    expect(state.playlists.single.cover, cover);
    expect(state.history, isEmpty);
    expect(state.albumHistory, isEmpty);

    // The same state is what a restart finds, without opening the engine.
    expect(container.read(persistenceProvider), PersistenceStatus.ready);
    container.dispose();
    final restarted = await launch();
    expect(restarted.read(libraryProvider).playlists.single.trackIds, [
      third.id,
    ]);
    expect(restarted.read(playbackProvider).queue, [first.id, third.id]);
    expect(restarted.read(playbackProvider).current?.id, third.id);
  });

  test('a removed track of a restored session keeps the engine idle', () async {
    final first = await launch();
    await first.read(libraryScanProvider.notifier).start();
    final tracks = first.read(libraryProvider).tracks;
    first.read(playbackProvider.notifier)
      ..open(tracks, tracks.first)
      ..seek(20);
    await pumpEventQueue();
    first.dispose();

    final enginesBefore = engineCount;
    final second = await launch();
    source.files[_phone]!.removeAt(0);
    await second.read(libraryScanProvider.notifier).start();

    final session = second.read(playbackProvider);
    expect(session.current?.id, tracks[1].id);
    expect(session.restoredPosition, Duration.zero);
    expect(engineCount, enginesBefore);

    source.files[_phone]!.clear();
    await second.read(libraryScanProvider.notifier).start();
    expect(second.read(playbackProvider).entries, isEmpty);
  });

  test('a rescan without removals leaves playback and storage alone', () async {
    final container = await launch();
    final controller = container.read(libraryScanProvider.notifier);
    await controller.start();
    final tracks = container.read(libraryProvider).tracks;
    container.read(playbackProvider.notifier).open(tracks, tracks.first);
    await pumpEventQueue();
    final collections = container.read(libraryProvider).collections;
    final entries = container.read(playbackProvider).entries;

    await controller.start();

    expect(container.read(libraryProvider).collections, collections);
    expect(container.read(playbackProvider).entries, same(entries));
    expect(container.read(playbackProvider).playing, isTrue);
  });

  test('new addresses for the same files do not disturb playback', () async {
    final container = await launch();
    final scan = container.read(libraryScanProvider.notifier);
    await scan.start();
    final tracks = container.read(libraryProvider).tracks;
    final playback = container.read(playbackProvider.notifier)
      ..open(tracks, tracks.first);
    await pumpEventQueue();
    playback.seek(20);
    await pumpEventQueue();

    source
      ..indexVersion = 'v2'
      ..files[_phone] = [
        for (final (index, album) in ['One', 'Two', 'Three'].indexed)
          discovered(index + 11, album: album, path: 'Music/${index + 1}.mp3'),
      ];
    await scan.start();
    await pumpEventQueue();
    PlaybackSessionState session() => container.read(playbackProvider);
    expect(session().current!.id, tracks.first.id);
    expect(session().current!.source, isNot(tracks.first.source));
    expect(container.read(playbackPositionProvider), 20);

    playback.togglePlay();
    await pumpEventQueue();
    expect(session().playing, isFalse);
    expect(container.read(playbackPositionProvider), 20);
    playback.togglePlay();
    await pumpEventQueue();
    expect(session().playing, isTrue);
    expect(container.read(playbackPositionProvider), 20);

    // The end of the track still advances, using the new address.
    engine.completeTrack();
    await pumpEventQueue();
    expect(session().current!.id, tracks[1].id);
    expect(session().currentSource!.pathSegments.last, '12');
    expect(session().playing, isTrue);
  });

  test('a canceled or failed scan keeps the library', () async {
    final container = await launch();
    final controller = container.read(libraryScanProvider.notifier);
    await controller.start();

    source.files[_phone]!.removeAt(0);
    source.onPage = () async => controller.cancel();
    await controller.start();
    expect(status(container), LibraryScanStatus.idle);

    source
      ..onPage = null
      ..failure = MusicSourceFailure.unavailable;
    await controller.start();
    expect(status(container), LibraryScanStatus.failed);

    source
      ..failure = null
      ..onPage = () async => source.access = MusicAccess.denied;
    await controller.start();
    expect(status(container), LibraryScanStatus.accessDenied);
    expect(container.read(libraryProvider).tracks, hasLength(3));
  });

  test('two requests run one scan', () async {
    final container = await launch();
    final controller = container.read(libraryScanProvider.notifier);
    final gate = Completer<void>();
    source.onPage = () => gate.future;

    final running = controller.start();
    await pumpEventQueue();
    await controller.start();
    await controller.refreshAccess();
    gate.complete();
    await running;

    expect(source.requestCount, 1);
    expect(container.read(libraryProvider).tracks, hasLength(3));
  });

  test('a database failure is reported without song metadata', () async {
    final errors = <FlutterErrorDetails>[];
    final original = FlutterError.onError;
    FlutterError.onError = errors.add;
    addTearDown(() => FlutterError.onError = original);
    final container = await launch();
    // The same media ID twice violates the staging table's primary key.
    source.files[_phone] = [discovered(1, title: 'Private'), discovered(1)];

    await container.read(libraryScanProvider.notifier).start();

    expect(status(container), LibraryScanStatus.failed);
    expect('${errors.single.exception}', startsWith('SqliteException('));
    expect('${errors.single}', isNot(contains('Private')));
  });
}
