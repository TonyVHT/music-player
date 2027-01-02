import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:musixflow/app/audio_engine_provider.dart';
import 'package:musixflow/app/bootstrap.dart';
import 'package:musixflow/app/persistence.dart';
import 'package:musixflow/app/preferences.dart';
import 'package:musixflow/core/database/app_database.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/equalizer/application/equalizer_controller.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/library/domain/library_repository.dart';
import 'package:musixflow/features/playback/application/playback_progress.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';

import '../../support/database_fixture.dart';
import '../../support/equalizer_fixture.dart';
import '../../support/interface_harness.dart';
import '../../support/library_fixture.dart';

void main() {
  late AppDatabase database;
  late AppRepositories repositories;
  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repositories = driftRepositories(database);
  });
  tearDown(() => database.close());

  /// Starts the app's state as bootstrap does, over the same database.
  Future<ProviderContainer> launch({
    LibraryRepository? library,
    Preferences? preferences,
  }) async {
    final container = ProviderContainer(
      overrides: [
        audioEngineFactoryProvider.overrideWithValue(InterfaceAudioEngine.new),
        repositoriesProvider.overrideWithValue((
          library: library ?? repositories.library,
          coverImages: repositories.coverImages,
          trackScan: repositories.trackScan,
          playback: repositories.playback,
          equalizer: repositories.equalizer,
          preferences: repositories.preferences,
        )),
        savedPreferencesProvider.overrideWithValue(
          preferences ?? await repositories.preferences.load(),
        ),
      ],
    );
    addTearDown(container.dispose);
    final loaded = Completer<void>();
    container.listen(persistenceProvider, (_, status) {
      if (status != PersistenceStatus.loading && !loaded.isCompleted) {
        loaded.complete();
      }
    }, fireImmediately: true);
    await loaded.future;
    return container;
  }

  test(
    'a restart restores collections, session, sound, and settings',
    () async {
      await storeTracks(database, sampleTracks);
      final first = await launch();
      final tracks = first.read(libraryProvider).tracks;
      final library = first.read(libraryProvider.notifier);
      final playlist = library.createPlaylist('Viaje');
      library
        ..addTracks(playlist, [tracks[2].id, tracks[0].id])
        ..toggleFavorite(tracks[1].id)
        ..toggleAlbumFavorite(tracks[4].albumId)
        ..recordHistory(tracks[3].id);
      first.read(equalizerProvider.notifier)
        ..setBand(0, 4)
        ..savePreset('Mío');
      first.read(preferencesProvider.notifier)
        ..setLanguage('es')
        ..setTheme(ThemeMode.light)
        ..setLibraryLayout(LibraryLayout.grid);
      final playback = first.read(playbackProvider.notifier)
        ..open(tracks, tracks[1]);
      await pumpEventQueue();
      playback
        ..seek(30)
        ..toggleShuffle()
        ..cycleRepeat()
        ..setContinueAfterAlbum(false);
      await pumpEventQueue();
      final queue = first.read(playbackProvider).queue;
      first.dispose();

      final second = await launch();

      final state = second.read(libraryProvider);
      expect(
        state.tracks.map((t) => t.title),
        sampleTracks.map((t) => t.title),
      );
      expect(state.playlists.single.name, 'Viaje');
      expect(state.playlists.single.trackIds, [tracks[2].id, tracks[0].id]);
      expect(state.favorites, {tracks[1].id});
      expect(state.favoriteAlbums, {tracks[4].albumId});
      expect(state.history, [tracks[3].id]);
      expect(state.albumHistory, [tracks[3].albumId]);
      expect(state.lastPlayedId, tracks[1].id);
      final session = second.read(playbackProvider);
      expect(session.queue, queue);
      expect(session.current?.id, tracks[1].id);
      expect(session.playing, isFalse);
      expect(session.shuffle, isTrue);
      expect(session.repeat, PlaybackRepeatMode.queue);
      expect(session.continueAfterAlbum, isFalse);
      expect(second.read(playbackPositionProvider), 30);
      final equalizer = second.read(equalizerProvider);
      expect(equalizer.bands.gains.first, 4);
      expect(equalizer.presets.single.name, 'Mío');
      expect(equalizer.preset, equalizer.presets.single.id);
      final preferences = second.read(preferencesProvider);
      expect(preferences.language, 'es');
      expect(preferences.theme, ThemeMode.light);
      expect(preferences.libraryLayout, LibraryLayout.grid);
    },
  );

  test('IDs created after a restart never replace saved ones', () async {
    final first = await launch();
    first.read(libraryProvider.notifier).createPlaylist('One');
    first.read(equalizerProvider.notifier).savePreset('One');
    await pumpEventQueue();
    first.dispose();

    final second = await launch();
    second.read(libraryProvider.notifier).createPlaylist('Two');
    second.read(equalizerProvider.notifier).savePreset('Two');
    await pumpEventQueue();

    final ids = second.read(libraryProvider).playlists.map((p) => p.id);
    expect(ids.toSet(), hasLength(2));
    final presets = second.read(equalizerProvider).presets.map((p) => p.id);
    expect(presets.toSet(), hasLength(2));
    final stored = await repositories.library.loadCollections();
    expect(stored.playlists.map((p) => p.name), ['One', 'Two']);
  });

  test('data that cannot be read is reported and never overwritten', () async {
    final library = _FakeLibrary()..loadError = Exception('unreadable');
    final errors = _captureErrors();

    final container = await launch(library: library);
    container.read(libraryProvider.notifier).createPlaylist('New');
    container.read(preferencesProvider.notifier).setLanguage('es');
    await pumpEventQueue();

    expect(container.read(persistenceProvider), PersistenceStatus.loadFailed);
    expect(errors, hasLength(1));
    expect(library.saved, isEmpty);
    expect((await repositories.preferences.load()).language, 'system');
  });

  test('saved data loads although nothing can be written', () async {
    final ids = await storeTracks(database, sampleTracks);
    final first = await launch();
    first.read(libraryProvider.notifier).createPlaylist('Viaje');
    final tracks = first.read(libraryProvider).tracks;
    first.read(playbackProvider.notifier).open(tracks.take(3), tracks[1]);
    await pumpEventQueue();
    first.dispose();
    // Work that loading finds pending: an unused image and a gap in the queue.
    await repositories.coverImages.add(Uint8List(1));
    await removeTrack(database, ids.first);
    final errors = _captureErrors();
    await refuseWrites(database);

    final second = await launch();
    expect(second.read(persistenceProvider), PersistenceStatus.ready);
    expect(second.read(libraryProvider).playlists.single.name, 'Viaje');
    expect(second.read(playbackProvider).current?.id, ids[1]);
    expect(errors, hasLength(1));

    second.read(libraryProvider.notifier).createPlaylist('Otra');
    await pumpEventQueue();
    expect(second.read(persistenceProvider), PersistenceStatus.saveFailed);

    await acceptWrites(database);
    second.read(persistenceProvider.notifier).retry();
    await pumpEventQueue();
    expect(second.read(persistenceProvider), PersistenceStatus.ready);
    second.dispose();
    final third = await launch();
    expect(third.read(libraryProvider).playlists, hasLength(2));
  });

  test('a failed save is reported and included in a later one', () async {
    final library = _FakeLibrary();
    final errors = _captureErrors();
    final container = await launch(library: library);
    final controller = container.read(libraryProvider.notifier);

    library.saveError = Exception('disk full');
    controller.createPlaylist('One');
    await pumpEventQueue();
    expect(container.read(persistenceProvider), PersistenceStatus.saveFailed);
    expect(errors, hasLength(1));

    // Another store working again is enough to retry the library.
    library.saveError = null;
    container.read(preferencesProvider.notifier).setLanguage('es');
    await pumpEventQueue();

    expect(container.read(persistenceProvider), PersistenceStatus.ready);
    expect(library.saved.single.playlists.single.name, 'One');
  });

  test('a retry never replaces a newer change being written', () async {
    final library = _FakeLibrary();
    _captureErrors();
    final container = await launch(library: library);
    final controller = container.read(libraryProvider.notifier);
    library.saveError = Exception('disk full');
    controller.createPlaylist('One');
    await pumpEventQueue();

    library.saveError = null;
    final gate = library.gate = Completer<void>();
    controller.createPlaylist('Two');
    await pumpEventQueue();
    // Another store succeeding asks the library to retry its failed value.
    container.read(preferencesProvider.notifier).setLanguage('es');
    await pumpEventQueue();
    gate.complete();
    await pumpEventQueue();

    expect(container.read(persistenceProvider), PersistenceStatus.ready);
    expect(library.saved.map((value) => value.playlists.length), [2]);
  });

  test('unreadable preferences are never overwritten', () async {
    await repositories.preferences.save(
      const Preferences(libraryLayout: LibraryLayout.grid),
    );
    await database.customStatement(
      "UPDATE interface_preferences SET theme = 'sepia'",
    );
    final errors = _captureErrors();

    final container = await launch(preferences: const Preferences());
    container.read(preferencesProvider.notifier).setLanguage('es');
    await pumpEventQueue();

    expect(container.read(persistenceProvider), PersistenceStatus.loadFailed);
    expect(errors, hasLength(1));
    final stored = await database
        .select(database.interfacePreferences)
        .getSingle();
    expect(stored.language, 'system');
    expect(stored.theme, 'sepia');
    expect(stored.libraryLayout, 'grid');
  });

  test('preferences missed by bootstrap are restored', () async {
    await repositories.preferences.save(
      const Preferences(theme: ThemeMode.light),
    );

    final container = await launch(preferences: const Preferences());
    expect(container.read(preferencesProvider).theme, ThemeMode.light);
    container.read(preferencesProvider.notifier).setLanguage('es');
    await pumpEventQueue();

    final stored = await repositories.preferences.load();
    expect((stored.language, stored.theme), ('es', ThemeMode.light));
  });

  test('changes made during a write are stored once, in order', () async {
    final library = _FakeLibrary();
    final container = await launch(library: library);
    final controller = container.read(libraryProvider.notifier);
    final gate = library.gate = Completer<void>();

    controller.createPlaylist('One');
    await pumpEventQueue();
    controller
      ..createPlaylist('Two')
      ..createPlaylist('Three');
    gate.complete();
    await pumpEventQueue();

    expect(library.saved.map((value) => value.playlists.length), [1, 3]);
    expect(library.previous.map((value) => value.playlists.length), [0, 1]);
  });
}

List<FlutterErrorDetails> _captureErrors() {
  final errors = <FlutterErrorDetails>[];
  final original = FlutterError.onError;
  FlutterError.onError = errors.add;
  addTearDown(() => FlutterError.onError = original);
  return errors;
}

class _FakeLibrary implements LibraryRepository {
  Exception? loadError, saveError;
  Completer<void>? gate;
  final saved = <LibraryCollections>[], previous = <LibraryCollections>[];

  @override
  Future<List<Track>> loadTracks() async => const [];

  @override
  Future<LibraryCollections> loadCollections() async {
    if (loadError case final error?) throw error;
    return const LibraryCollections();
  }

  @override
  Future<void> saveCollections(
    LibraryCollections next, {
    required LibraryCollections previous,
  }) async {
    await gate?.future;
    if (saveError case final error?) throw error;
    saved.add(next);
    this.previous.add(previous);
  }
}
