import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/audio/audio_engine_failure.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/core/storage/storage_availability.dart';
import 'package:musixflow/features/playback/application/playback_progress.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';

import '../../../../support/interface_harness.dart';
import '../../../../support/library_fixture.dart';

void main() {
  for (final failure in [
    AudioEngineFailure.storageUnavailable,
    AudioEngineFailure.unsupportedFormat,
    AudioEngineFailure.sourceUnavailable,
    AudioEngineFailure.outputUnavailable,
  ]) {
    testWidgets('retry after $failure never restores another source position', (
      tester,
    ) async {
      final events = StreamController<StorageVolumeStatus>.broadcast();
      addTearDown(events.close);
      final selected = Track(
        'selected',
        'Selected song',
        '',
        '',
        '',
        60,
        0,
        source: Uri.file('/storage/CARD/selected.flac'),
        storageVolumeId: 'card',
      );
      final tracks = [sampleTracks.first, selected];
      final engine = InterfaceAudioEngine();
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
      playback.seek(30);
      await tester.pump();
      final original = engine.onOpen!;
      if (failure == AudioEngineFailure.storageUnavailable) {
        events.add(const StorageVolumeStatus(id: 'card', available: false));
        await tester.pump();
      } else {
        engine.onOpen = (source) async {
          if (source == selected.source) throw failure;
          await original(source);
        };
      }
      playback.selectQueue(1);
      await tester.pump();
      expect(container.read(playbackProvider).current?.id, selected.id);
      expect(container.read(playbackProvider).failure, failure);
      expect(container.read(playbackProvider).playing, isFalse);
      engine.onOpen = original;
      events.add(const StorageVolumeStatus(id: 'card', available: true));
      await tester.pump();
      final seekCount = engine.soughtPositions.length;
      expect(playback.retry(), isTrue);
      await tester.pump();
      expect(container.read(playbackProvider).current?.id, selected.id);
      expect(container.read(playbackProvider).playing, isTrue);
      expect(container.read(playbackProvider).failure, isNull);
      expect(container.read(playbackPositionProvider), 0);
      expect(engine.soughtPositions, hasLength(seekCount));
      expect(engine.openedSources.last, selected.source);
    });
  }

  for (final failure in [
    AudioEngineFailure.outputUnavailable,
    AudioEngineFailure.unsupportedFormat,
  ]) {
    testWidgets(
      'retry of the same opened source restores position on $failure',
      (tester) async {
        final engine = InterfaceAudioEngine();
        final container = interfaceContainer(engine: engine);
        addTearDown(container.dispose);
        final playback = container.read(playbackProvider.notifier);
        playback.setContinueAfterAlbum(false);
        playback.open(sampleTracks.take(1), sampleTracks.first);
        await tester.pump();
        playback.seek(30);
        await tester.pump();
        engine.emitFailure(failure);
        await tester.pump();
        expect(container.read(playbackProvider).failure, failure);
        expect(playback.retry(), isTrue);
        await tester.pump();
        expect(container.read(playbackProvider).playing, isTrue);
        expect(container.read(playbackProvider).failure, isNull);
        expect(container.read(playbackPositionProvider), 30);
        expect(engine.soughtPositions.last, const Duration(seconds: 30));
      },
    );
  }
}
