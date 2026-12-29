import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/app/storage_availability_provider.dart';
import 'package:musixflow/core/audio/audio_engine_failure.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/core/storage/storage_availability.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/playback/application/playback_progress.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';

import '../../../../support/interface_harness.dart';
import '../../../../support/library_fixture.dart';

void main() {
  final card = Track(
    'card',
    'Card song',
    '',
    '',
    '',
    60,
    0,
    source: Uri.file('/storage/CARD/song.flac'),
    storageVolumeId: 'card',
  );
  final cardRemoved = StorageVolumeStatus(
    id: 'card',
    available: false,
    root: Uri.file('/storage/CARD'),
  );

  for (final action in ['completion', 'next', 'selection', 'paused-next']) {
    testWidgets('a mixed queue skips an already unavailable card on $action', (
      tester,
    ) async {
      final events = StreamController<StorageVolumeStatus>.broadcast();
      addTearDown(events.close);
      final engine = InterfaceAudioEngine();
      final tracks = [sampleTracks.first, card, sampleTracks[2]];
      final container = interfaceContainer(
        engine: engine,
        tracks: tracks,
        storageEvents: events.stream,
      );
      addTearDown(container.dispose);
      final playback = container.read(playbackProvider.notifier);
      playback.setContinueAfterAlbum(false);
      playback.open(tracks, tracks.first);
      await tester.pump();
      events.add(cardRemoved);
      await tester.pump();
      expect(container.read(playbackProvider).playing, isTrue);
      if (action == 'paused-next') {
        playback.togglePlay();
        await tester.pump();
      }
      switch (action) {
        case 'completion':
          engine.completeTrack();
        case 'selection':
          playback.selectQueue(1);
        default:
          playback.skip(1);
      }
      await tester.pump();
      final state = container.read(playbackProvider);
      expect(state.current?.id, tracks.last.id);
      expect(state.playing, action != 'paused-next');
      expect(state.failure, isNull);
      expect(state.skippedCount, 1);
      expect(state.queue, tracks.map((track) => track.id));
      expect(engine.openedSources, [tracks.first.source, tracks.last.source]);
      expect(container.read(libraryProvider).tracks, tracks);
    });
  }

  testWidgets(
    'repeated removal events do not interrupt skipping an already unavailable card',
    (tester) async {
      final events = StreamController<StorageVolumeStatus>.broadcast();
      addTearDown(events.close);
      final engine = InterfaceAudioEngine();
      final tracks = [sampleTracks.first, card, sampleTracks[2]];
      final container = interfaceContainer(
        engine: engine,
        tracks: tracks,
        storageEvents: events.stream,
      );
      addTearDown(container.dispose);
      final playback = container.read(playbackProvider.notifier);
      playback.open(tracks, tracks.first);
      await tester.pump();
      events.add(cardRemoved);
      await tester.pump();
      final pause = Completer<void>();
      final original = engine.onPause!;
      engine.onPause = () async {
        await pause.future;
        await original();
      };
      engine.completeTrack();
      await tester.pump();
      events.add(cardRemoved);
      await tester.pump();
      pause.complete();
      await tester.pump();
      expect(container.read(playbackProvider).current?.id, tracks.last.id);
      expect(container.read(playbackProvider).playing, isTrue);
      expect(container.read(playbackProvider).failure, isNull);
      expect(engine.openedSources, [tracks.first.source, tracks.last.source]);
    },
  );

  testWidgets(
    'removing the playing card pauses a mixed queue but manual Next can select the phone',
    (tester) async {
      final events = StreamController<StorageVolumeStatus>.broadcast();
      addTearDown(events.close);
      final engine = InterfaceAudioEngine();
      final tracks = [card, sampleTracks.first];
      final container = interfaceContainer(
        engine: engine,
        tracks: tracks,
        storageEvents: events.stream,
      );
      addTearDown(container.dispose);
      final playback = container.read(playbackProvider.notifier);
      playback.open(tracks, card);
      await tester.pump();
      playback.seek(12);
      await tester.pump();
      events.add(cardRemoved);
      await tester.pump();
      expect(container.read(playbackProvider).current?.id, card.id);
      expect(container.read(playbackProvider).playing, isFalse);
      expect(container.read(playbackPositionProvider), 12);
      expect(
        container.read(playbackProvider).failure,
        AudioEngineFailure.storageUnavailable,
      );
      expect(engine.openedSources, [card.source]);
      expect(container.read(playbackProvider).canNavigate, isTrue);
      playback.skip(1);
      await tester.pump();
      expect(container.read(playbackProvider).current?.id, tracks.last.id);
      expect(container.read(playbackProvider).playing, isFalse);
      expect(container.read(playbackProvider).failure, isNull);
      expect(container.read(playbackPositionProvider), 0);
      playback.togglePlay();
      await tester.pump();
      expect(container.read(playbackProvider).playing, isTrue);
    },
  );

  testWidgets(
    'SD removal during automatic continuation removes its provisional entry and ignores late completion',
    (tester) async {
      final events = StreamController<StorageVolumeStatus>.broadcast();
      addTearDown(events.close);
      final pending = Completer<void>();
      final card = Track(
        'card',
        'Card song',
        '',
        '',
        '',
        30,
        0,
        source: Uri.file('/storage/CARD/a.flac'),
        storageVolumeId: 'card',
      );
      final engine = InterfaceAudioEngine();
      final original = engine.onOpen!;
      engine.onOpen = (source) async {
        if (source == card.source) await pending.future;
        await original(source);
      };
      final container = interfaceContainer(
        engine: engine,
        tracks: [sampleTracks.first, card],
        storageEvents: events.stream,
      );
      addTearDown(container.dispose);
      final playback = container.read(playbackProvider.notifier);
      playback.open([sampleTracks.first], sampleTracks.first);
      await tester.pump();
      engine.completeTrack();
      await tester.pump();
      expect(container.read(playbackProvider).isOpening, isTrue);
      events.add(
        StorageVolumeStatus(
          id: 'card',
          available: false,
          root: Uri.file('/storage/CARD'),
        ),
      );
      await tester.pump();
      pending.complete();
      await tester.pump();
      expect(container.read(playbackProvider).queue, ['t1']);
      expect(
        container.read(playbackProvider).failure,
        AudioEngineFailure.storageUnavailable,
      );
      expect(container.read(playbackProvider).playing, isFalse);
      expect(engine.intent.value, isFalse);
      expect(container.read(libraryProvider).lastPlayedId, 't1');
    },
  );

  for (final sourceKind in ['file', 'media-volume', 'legacy-media']) {
    testWidgets(
      'SD removal pauses $sourceKind sources and remount requires manual retry',
      (tester) async {
        final events = StreamController<StorageVolumeStatus>.broadcast();
        addTearDown(events.close);
        final tracks = [
          for (var i = 0; i < 2000; i++)
            Track(
              't$i',
              'Track $i',
              'Artist',
              'Album',
              '',
              30,
              0,
              source: switch (sourceKind) {
                'file' => Uri.file('/storage/TEST-SD/music/$i.flac'),
                'media-volume' => Uri.parse(
                  'content://media/test-sd/audio/media/$i',
                ),
                _ => Uri.parse('content://media/external/audio/media/$i'),
              },
              storageVolumeId: sourceKind == 'legacy-media' ? 'test-sd' : null,
            ),
        ];
        final engine = InterfaceAudioEngine();
        final container = interfaceContainer(
          engine: engine,
          tracks: tracks,
          storageEvents: events.stream,
        );
        addTearDown(container.dispose);
        final library = container.read(libraryProvider.notifier);
        final playlist = library.createPlaylist('Keep');
        library.addTracks(playlist, ['t0']);
        library.toggleFavorite('t0');
        final playback = container.read(playbackProvider.notifier);
        playback.open(tracks.take(1), tracks.first);
        await tester.pump();
        playback.seek(12);
        await tester.pump();
        final beforeLibrary = container.read(libraryProvider);
        final beforeEntries = container.read(playbackProvider).entries;
        events.add(
          StorageVolumeStatus(
            id: 'test-sd',
            available: false,
            root: Uri.file('/storage/TEST-SD'),
          ),
        );
        await tester.pump();
        expect(
          container.read(playbackProvider).failure,
          AudioEngineFailure.storageUnavailable,
        );
        expect(container.read(playbackProvider).playing, isFalse);
        expect(engine.intent.value, isFalse);
        expect(engine.openedSources, hasLength(1));
        expect(
          identical(container.read(playbackProvider).entries, beforeEntries),
          isTrue,
        );
        expect(
          identical(container.read(libraryProvider), beforeLibrary),
          isTrue,
        );
        expect(playback.retry(), isFalse);
        events.add(
          StorageVolumeStatus(
            id: 'test-sd',
            available: true,
            root: Uri.file('/storage/TEST-SD'),
          ),
        );
        await tester.pump();
        expect(container.read(playbackProvider).playing, isFalse);
        expect(
          container.read(playbackProvider).failure,
          AudioEngineFailure.storageUnavailable,
        );
        expect(engine.openedSources, hasLength(1));
        expect(playback.retry(), isTrue);
        await tester.pump();
        expect(container.read(playbackProvider).playing, isTrue);
        expect(container.read(playbackProvider).failure, isNull);
        expect(container.read(playbackPositionProvider), 12);
        expect(container.read(libraryProvider).favorites, {'t0'});
        expect(container.read(libraryProvider).playlists.single.trackIds, [
          't0',
        ]);
      },
    );
  }

  testWidgets('a card already unavailable is never probed on selection', (
    tester,
  ) async {
    final events = StreamController<StorageVolumeStatus>.broadcast();
    addTearDown(events.close);
    final track = Track(
      'card',
      'Track',
      '',
      '',
      '',
      30,
      0,
      source: Uri.file('/storage/CARD/a.flac'),
    );
    final engine = InterfaceAudioEngine();
    final container = interfaceContainer(
      engine: engine,
      tracks: [track],
      storageEvents: events.stream,
    );
    addTearDown(container.dispose);
    final playback = container.read(playbackProvider.notifier);
    events.add(
      StorageVolumeStatus(
        id: 'card',
        available: false,
        root: Uri.file('/storage/CARD'),
      ),
    );
    await tester.pump();
    playback.open([track], track);
    await tester.pump();
    expect(engine.openedSources, isEmpty);
    expect(
      container.read(playbackProvider).failure,
      AudioEngineFailure.storageUnavailable,
    );
  });

  testWidgets('a failed monitor does not invent loss of access', (
    tester,
  ) async {
    final events = StreamController<StorageVolumeStatus>.broadcast();
    addTearDown(events.close);
    final container = interfaceContainer(storageEvents: events.stream);
    addTearDown(container.dispose);
    container.read(playbackProvider);
    events.addError(StorageMonitoringFailure.unavailable);
    await tester.pump();
    expect(
      container.read(storageAvailabilityProvider).monitoringFailed,
      isTrue,
    );
    expect(container.read(playbackProvider).failure, isNull);
  });
}
