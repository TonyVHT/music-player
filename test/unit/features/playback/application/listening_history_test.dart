import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/app/audio_engine_provider.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/playback/application/playback_progress.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';

import '../../../../support/interface_harness.dart';
import '../../../../support/library_fixture.dart';

void main() {
  late InterfaceAudioEngine engine;
  late ProviderContainer container;
  late PlaybackSessionController playback;
  late int enginesCreated;

  setUp(() {
    engine = InterfaceAudioEngine();
    enginesCreated = 0;
    container = ProviderContainer(
      overrides: [
        libraryTracksProvider.overrideWithValue(sampleTracks),
        audioEngineFactoryProvider.overrideWithValue(() {
          enginesCreated++;
          return engine;
        }),
      ],
    );
    addTearDown(container.dispose);
    playback = container.read(playbackProvider.notifier);
  });

  Future<void> listen({required int from, required int seconds}) async {
    for (var second = from + 1; second <= from + seconds; second++) {
      engine.positionState.update(Duration(seconds: second));
      await pumpEventQueue();
    }
  }

  List<String> history() => container.read(libraryProvider).history;
  int position() => container.read(playbackPositionProvider);

  for (final (name, landing) in [('after', 63), ('before', 57)]) {
    test(
      'a seek that lands $name its target does not stop the count',
      () async {
        playback.open(sampleTracks, sampleTracks.first);
        await pumpEventQueue();
        await listen(from: 0, seconds: 4);
        engine.onSeek = (_) async =>
            engine.positionState.update(Duration(seconds: landing));
        playback.seek(60);
        await pumpEventQueue();

        await listen(from: landing, seconds: 5);
        expect(history(), isEmpty);
        await listen(from: landing + 5, seconds: 2);
        expect(history(), [sampleTracks.first.id]);
      },
    );
  }

  test('a short seek that lands late does not stop the count', () async {
    playback.open(sampleTracks, sampleTracks.first);
    await pumpEventQueue();
    await listen(from: 0, seconds: 4);
    engine.onSeek = (_) async =>
        engine.positionState.update(const Duration(milliseconds: 5500));
    playback.seek(4);
    await pumpEventQueue();
    await listen(from: 5, seconds: 8);
    expect(history(), [sampleTracks.first.id]);
  });

  test('the time skipped by a short seek does not count', () async {
    playback.open(sampleTracks, sampleTracks.first);
    await pumpEventQueue();
    await listen(from: 0, seconds: 9);
    engine.onSeek = (_) async {};
    playback.seek(10);
    await pumpEventQueue();
    // The engine still reports where it was before it moves.
    for (final milliseconds in [9100, 10000, 10500]) {
      engine.positionState.update(Duration(milliseconds: milliseconds));
      await pumpEventQueue();
    }
    expect(history(), isEmpty);
  });

  test(
    'removing a song before anything plays keeps the engine asleep',
    () async {
      sampleTracks.take(2).forEach(playback.enqueue);
      playback.seek(30);
      playback.removeQueue(0);
      await pumpEventQueue();
      expect(container.read(playbackProvider).current?.id, sampleTracks[1].id);
      expect(position(), 0);
      expect(enginesCreated, 0);
    },
  );

  test('playing the last song again counts as listening to it again', () async {
    playback.setContinueAfterAlbum(false);
    playback.open([sampleTracks.first], sampleTracks.first);
    await pumpEventQueue();
    await listen(from: 0, seconds: 11);
    engine.completeTrack();
    await pumpEventQueue();
    container.read(libraryProvider.notifier).recordHistory(sampleTracks[1].id);

    playback.togglePlay();
    engine.positionState.update(Duration.zero);
    await pumpEventQueue();
    await listen(from: 0, seconds: 11);
    expect(history().first, sampleTracks.first.id);
  });

  test('seeking in a queue that has not opened waits for play', () async {
    playback.enqueue(sampleTracks.first);
    playback.seek(30);
    await pumpEventQueue();
    expect(position(), 30);
    expect(enginesCreated, 0);

    playback.togglePlay();
    await pumpEventQueue();
    expect(engine.openedSources, [sampleTracks.first.source]);
    expect(engine.soughtPositions, [const Duration(seconds: 30)]);
  });

  test('a song added again after clearing the queue starts over', () async {
    playback.open(sampleTracks, sampleTracks.first);
    await pumpEventQueue();
    await listen(from: 0, seconds: 5);
    playback.clear();
    await pumpEventQueue();

    playback.enqueue(sampleTracks.first);
    expect(position(), 0);
    playback.seek(30);
    await pumpEventQueue();
    expect(engine.soughtPositions, isEmpty);
    expect(position(), 30);
  });
}
