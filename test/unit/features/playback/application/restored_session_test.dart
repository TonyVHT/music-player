import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/app/audio_engine_provider.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/playback/application/playback_progress.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';
import 'package:musixflow/features/playback/domain/playback_session_repository.dart';

import '../../../../support/interface_harness.dart';
import '../../../../support/library_fixture.dart';

void main() {
  late InterfaceAudioEngine engine;
  late ProviderContainer container;
  late int enginesCreated;
  late PlaybackSessionController playback;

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
    final entries = [
      for (final track in sampleTracks.take(3))
        PlaybackEntry('restored-${track.id}', track.id),
    ];
    container.read(libraryProvider.notifier).remember(sampleTracks[1].id);
    playback.restore(
      SavedPlaybackSession(
        entries: entries,
        orderedEntries: entries,
        cursor: 1,
        position: const Duration(seconds: 42),
        repeat: PlaybackRepeatMode.queue,
        lastPlayedId: sampleTracks[1].id,
      ),
    );
  });

  PlaybackSessionState state() => container.read(playbackProvider);

  test('it shows the saved position, paused, without an engine', () {
    expect(state().current?.id, sampleTracks[1].id);
    expect(state().playing, isFalse);
    expect(state().repeat, PlaybackRepeatMode.queue);
    expect(container.read(playbackPositionProvider), 42);
    expect(container.read(playbackDurationProvider), sampleTracks[1].seconds);
    expect(enginesCreated, 0);
  });

  for (final (name, resume) in [
    ('play', (PlaybackSessionController c) => c.togglePlay()),
    ('resume', (PlaybackSessionController c) => c.resumeLast()),
    ('retry', (PlaybackSessionController c) => c.retry()),
  ]) {
    test('$name continues from the saved position', () async {
      resume(playback);
      await pumpEventQueue();

      expect(engine.openedSources, [sampleTracks[1].source]);
      expect(engine.soughtPositions, [const Duration(seconds: 42)]);
      expect(state().playing, isTrue);
      expect(state().restoredPosition, isNull);
      expect(container.read(playbackPositionProvider), 42);
    });
  }

  test('seeking before playing changes where it resumes', () async {
    playback.seek(100000);
    expect(container.read(playbackPositionProvider), sampleTracks[1].seconds);
    playback.seek(15);
    expect(enginesCreated, 0);

    playback.togglePlay();
    await pumpEventQueue();

    expect(engine.soughtPositions, [const Duration(seconds: 15)]);
  });

  test('Previous restarts the song, then selects the one before', () async {
    playback.skip(-1);
    expect(state().current?.id, sampleTracks[1].id);
    expect(container.read(playbackPositionProvider), 0);

    playback.skip(-1);
    await pumpEventQueue();

    expect(state().current?.id, sampleTracks[0].id);
    expect(state().playing, isFalse);
  });

  test('choosing another song discards the saved position', () async {
    playback.selectQueue(2);
    await pumpEventQueue();

    expect(engine.openedSources, [sampleTracks[2].source]);
    expect(engine.soughtPositions, isEmpty);
    expect(container.read(playbackPositionProvider), 0);
  });

  test('emptying the queue leaves no position behind', () {
    playback.clear();
    playback.enqueue(sampleTracks.first);

    expect(container.read(playbackPositionProvider), 0);
    expect(state().restoredPosition, isNull);
  });

  test('restoring an empty session leaves the player empty', () {
    playback.restore(const SavedPlaybackSession());

    expect(state().current, isNull);
    expect(state().restoredPosition, isNull);
  });
}
