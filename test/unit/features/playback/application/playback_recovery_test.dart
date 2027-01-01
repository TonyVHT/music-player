import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/app/audio_engine_provider.dart';
import 'package:musixflow/core/audio/audio_engine_failure.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/playback/application/playback_progress.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';

import '../../../../support/interface_harness.dart';
import '../../../../support/library_fixture.dart';

void main() {
  for (final scenario in [
    (sameSource: false, resume: false),
    (sameSource: true, resume: false),
    (sameSource: true, resume: true),
  ]) {
    testWidgets('emptying a failed queue allows fresh playback $scenario', (
      tester,
    ) async {
      final engine = InterfaceAudioEngine();
      final container = interfaceContainer(engine: engine);
      addTearDown(container.dispose);
      final playback = container.read(playbackProvider.notifier);
      playback.setContinueAfterAlbum(false);
      playback.open(sampleTracks.take(1), sampleTracks.first);
      await tester.pump();
      playback.seek(41);
      await tester.pump();
      engine.emitFailure(AudioEngineFailure.unsupportedFormat);
      await tester.pump();
      expect(
        container.read(playbackProvider).failure,
        AudioEngineFailure.unsupportedFormat,
      );
      playback.removeQueue(0);
      await tester.pump();
      expect(container.read(playbackProvider).current, isNull);
      expect(container.read(playbackProvider).failure, isNull);
      expect(container.read(playbackProvider).skippedCount, 0);
      final replacement = scenario.sameSource
          ? sampleTracks.first
          : sampleTracks[1];
      playback.enqueue(replacement);
      if (scenario.resume) {
        expect(playback.resumeLast(), isTrue);
      } else {
        playback.togglePlay();
      }
      await tester.pump();
      expect(container.read(playbackProvider).current?.id, replacement.id);
      expect(container.read(playbackProvider).failure, isNull);
      expect(container.read(playbackProvider).playing, isTrue);
      expect(container.read(playbackPositionProvider), 0);
      expect(engine.openedSources, [
        sampleTracks.first.source,
        replacement.source,
      ]);
    });
  }

  testWidgets('removing another queue entry retains the active error', (
    tester,
  ) async {
    final engine = InterfaceAudioEngine();
    final container = interfaceContainer(engine: engine);
    addTearDown(container.dispose);
    final playback = container.read(playbackProvider.notifier);
    playback.open(sampleTracks.take(3), sampleTracks.first);
    await tester.pump();
    engine.emitFailure(AudioEngineFailure.outputUnavailable);
    await tester.pump();
    playback.removeQueue(2);
    await tester.pump();
    expect(
      container.read(playbackProvider).failure,
      AudioEngineFailure.outputUnavailable,
    );
    expect(container.read(playbackProvider).current?.id, 't1');
    playback.removeQueue(0);
    await tester.pump();
    expect(container.read(playbackProvider).failure, isNull);
    expect(container.read(playbackProvider).current?.id, 't2');
    expect(container.read(playbackProvider).playing, isFalse);
  });

  for (final streamFailure in [false, true]) {
    testWidgets(
      'retry preserves a failure while restoring position (stream: $streamFailure)',
      (tester) async {
        final engine = InterfaceAudioEngine();
        final container = interfaceContainer(engine: engine);
        addTearDown(container.dispose);
        final playback = container.read(playbackProvider.notifier);
        playback.open(sampleTracks.take(2), sampleTracks.first);
        await tester.pump();
        playback.seek(41);
        await tester.pump();
        engine.emitFailure(AudioEngineFailure.outputUnavailable);
        await tester.pump();
        final pending = Completer<void>();
        engine.onSeek = (_) async {
          if (streamFailure) {
            engine.emitFailure(AudioEngineFailure.outputUnavailable);
            await pending.future;
          } else {
            throw AudioEngineFailure.outputUnavailable;
          }
        };
        final beforeRetry = engine.commands.length;
        expect(playback.retry(), isTrue);
        await tester.pump();
        if (streamFailure) {
          expect(container.read(playbackProvider).isOpening, isTrue);
          pending.complete();
          await tester.pump();
        }
        expect(
          container.read(playbackProvider).failure,
          AudioEngineFailure.outputUnavailable,
        );
        expect(container.read(playbackProvider).playing, isFalse);
        expect(container.read(playbackProvider).isOpening, isFalse);
        expect(engine.commands.skip(beforeRetry), ['open', 'seek', 'pause']);
        expect(engine.intent.value, isFalse);
      },
    );
  }

  testWidgets(
    'large source-less queues recover without recursion or allocating an engine early',
    (tester) async {
      final tracks = [
        for (var i = 0; i < 1000; i++)
          Track('missing$i', 'Unavailable', '', '', '', 30, 0),
        sampleTracks.first,
      ];
      final engine = InterfaceAudioEngine();
      final container = interfaceContainer(engine: engine, tracks: tracks);
      addTearDown(container.dispose);
      container.read(playbackProvider.notifier).open(tracks, tracks.first);
      await tester.pump();
      expect(container.read(playbackProvider).current?.id, 't1');
      expect(container.read(playbackProvider).skippedCount, 1000);
      expect(container.read(playbackProvider).playing, isTrue);
      expect(engine.commands, ['open', 'play']);
    },
  );

  testWidgets('an output failure while stopping a bad source halts recovery', (
    tester,
  ) async {
    final engine = InterfaceAudioEngine();
    engine.onOpen = (_) async => throw AudioEngineFailure.unsupportedFormat;
    engine.onPause = () async => throw AudioEngineFailure.outputUnavailable;
    final container = interfaceContainer(engine: engine);
    addTearDown(container.dispose);
    container
        .read(playbackProvider.notifier)
        .open(sampleTracks.take(3), sampleTracks.first);
    await tester.pump();
    expect(engine.openedSources, hasLength(1));
    expect(
      container.read(playbackProvider).failure,
      AudioEngineFailure.outputUnavailable,
    );
    expect(container.read(playbackProvider).playing, isFalse);
  });

  for (final failure in [
    AudioEngineFailure.unsupportedFormat,
    AudioEngineFailure.sourceUnavailable,
    AudioEngineFailure.unsupportedSource,
  ]) {
    testWidgets(
      'US-15 skips $failure and continues to the next playable occurrence',
      (tester) async {
        final engine = InterfaceAudioEngine();
        final original = engine.onOpen!;
        engine.onOpen = (source) async {
          if (source == sampleTracks[1].source) throw failure;
          await original(source);
        };
        final container = interfaceContainer(engine: engine);
        addTearDown(container.dispose);
        final playback = container.read(playbackProvider.notifier);
        playback.open(sampleTracks.take(3), sampleTracks.first);
        await tester.pump();
        playback.skip(1);
        await tester.pump();
        final state = container.read(playbackProvider);
        expect(state.current?.id, 't3');
        expect(state.playing, isTrue);
        expect(state.failure, isNull);
        expect(state.skippedCount, 1);
        expect(engine.openedSources, sampleTracks.take(3).map((t) => t.source));
        expect(container.read(libraryProvider).tracks, hasLength(8));
      },
    );
  }

  for (final repeat in PlaybackRepeatMode.values) {
    testWidgets('US-15 attempts each failing occurrence once with $repeat', (
      tester,
    ) async {
      final engine = InterfaceAudioEngine();
      engine.onOpen = (_) async => throw AudioEngineFailure.unsupportedFormat;
      final container = interfaceContainer(engine: engine);
      addTearDown(container.dispose);
      final playback = container.read(playbackProvider.notifier);
      playback.setContinueAfterAlbum(false);
      for (var i = 0; i < repeat.index; i++) {
        playback.cycleRepeat();
      }
      playback.open([
        sampleTracks.first,
        sampleTracks.first,
        sampleTracks[1],
      ], sampleTracks.first);
      await tester.pump();
      expect(engine.openedSources, [
        sampleTracks.first.source,
        sampleTracks.first.source,
        sampleTracks[1].source,
      ]);
      final state = container.read(playbackProvider);
      expect(state.playing, isFalse);
      expect(state.isOpening, isFalse);
      expect(state.failure, AudioEngineFailure.unsupportedFormat);
      expect(state.skippedCount, 3);
      expect(engine.intent.value, isFalse);
      await tester.pump();
      expect(engine.openedSources, hasLength(3));
    });
  }

  testWidgets('a source-less queue entry pauses old audio before recovering', (
    tester,
  ) async {
    const missing = Track(
      'missing',
      'Unavailable',
      'Artist',
      'Album',
      '',
      30,
      0,
    );
    final tracks = [sampleTracks.first, missing, sampleTracks[2]];
    final engine = InterfaceAudioEngine();
    final original = engine.onOpen!;
    bool? pausedBeforeRecovery;
    engine.onOpen = (source) async {
      if (source == tracks.last.source) {
        pausedBeforeRecovery = !engine.intent.value;
      }
      await original(source);
    };
    final container = ProviderContainer(
      overrides: [
        libraryTracksProvider.overrideWithValue(tracks),
        audioEngineFactoryProvider.overrideWithValue(() => engine),
      ],
    );
    addTearDown(container.dispose);
    final playback = container.read(playbackProvider.notifier);
    playback.open(tracks, tracks.first);
    await tester.pump();
    playback.skip(1);
    await tester.pump();
    expect(engine.commands, ['open', 'play', 'pause', 'open', 'play']);
    expect(pausedBeforeRecovery, isTrue);
    expect(container.read(playbackProvider).current?.id, tracks.last.id);
    expect(container.read(playbackProvider).skippedCount, 1);
    expect(engine.openedSources.last, tracks.last.source);
  });

  testWidgets('a final source-less entry keeps its error and stops old audio', (
    tester,
  ) async {
    const missing = Track('missing', 'Unavailable', '', '', '', 30, 0);
    final engine = InterfaceAudioEngine();
    final tracks = [sampleTracks.first, missing];
    final container = ProviderContainer(
      overrides: [
        libraryTracksProvider.overrideWithValue(tracks),
        audioEngineFactoryProvider.overrideWithValue(() => engine),
      ],
    );
    addTearDown(container.dispose);
    final playback = container.read(playbackProvider.notifier);
    playback.open(tracks, tracks.first);
    await tester.pump();
    playback.skip(1);
    await tester.pump();
    engine.positionState.update(const Duration(seconds: 1));
    await tester.pump();
    expect(engine.intent.value, isFalse);
    expect(
      container.read(playbackProvider).failure,
      AudioEngineFailure.sourceUnavailable,
    );
    expect(container.read(playbackProvider).playing, isFalse);
    expect(container.read(playbackPositionProvider), 0);
  });

  testWidgets(
    'late completion while selecting another track cannot skip the selection',
    (tester) async {
      final pending = Completer<void>();
      final engine = InterfaceAudioEngine();
      final original = engine.onOpen!;
      engine.onOpen = (source) async {
        if (source == sampleTracks[1].source) await pending.future;
        await original(source);
      };
      final container = interfaceContainer(engine: engine);
      addTearDown(container.dispose);
      final playback = container.read(playbackProvider.notifier);
      playback.open(sampleTracks.take(3), sampleTracks.first);
      await tester.pump();
      playback.selectQueue(1);
      engine.completeTrack();
      await tester.pump();
      expect(container.read(playbackProvider).current?.id, 't2');
      pending.complete();
      await tester.pump();
      expect(container.read(playbackProvider).current?.id, 't2');
      expect(engine.openedSources, [
        sampleTracks.first.source,
        sampleTracks[1].source,
      ]);
      expect(container.read(playbackProvider).playing, isTrue);
    },
  );

  testWidgets(
    'runtime source failures recover while output failures remain retryable',
    (tester) async {
      final engine = InterfaceAudioEngine();
      final container = interfaceContainer(engine: engine);
      addTearDown(container.dispose);
      final playback = container.read(playbackProvider.notifier);
      playback.open(sampleTracks.take(3), sampleTracks.first);
      await tester.pump();
      engine.emitFailure(AudioEngineFailure.unsupportedFormat);
      await tester.pump();
      expect(container.read(playbackProvider).current?.id, 't2');
      expect(container.read(playbackProvider).playing, isTrue);
      engine.emitFailure(AudioEngineFailure.outputUnavailable);
      await tester.pump();
      expect(container.read(playbackProvider).current?.id, 't2');
      expect(
        container.read(playbackProvider).failure,
        AudioEngineFailure.outputUnavailable,
      );
      expect(engine.intent.value, isFalse);
      engine.positionState.update(const Duration(seconds: 1));
      await tester.pump();
      expect(
        container.read(playbackProvider).failure,
        AudioEngineFailure.outputUnavailable,
      );
      expect(playback.retry(), isTrue);
      await tester.pump();
      expect(container.read(playbackProvider).playing, isTrue);
    },
  );

  testWidgets(
    'source failures during play cannot loop indefinitely with repeat enabled',
    (tester) async {
      final engine = InterfaceAudioEngine();
      engine.onPlay = () async =>
          engine.emitFailure(AudioEngineFailure.unsupportedFormat);
      final container = interfaceContainer(engine: engine);
      addTearDown(container.dispose);
      final playback = container.read(playbackProvider.notifier);
      playback.setContinueAfterAlbum(false);
      playback.cycleRepeat();
      playback.open(sampleTracks.take(3), sampleTracks.first);
      await tester.pump();
      expect(engine.openedSources, hasLength(3));
      expect(
        container.read(playbackProvider).failure,
        AudioEngineFailure.unsupportedFormat,
      );
      expect(container.read(playbackProvider).playing, isFalse);
    },
  );
}
