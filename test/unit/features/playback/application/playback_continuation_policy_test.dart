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

class _GrowingLibrary extends LibraryController {
  @override
  LibraryState build() => LibraryState(tracks: sampleTracks.take(3));

  void addTrack(Track track) =>
      state = state.copyWith(tracks: [...state.tracks, track]);
}

void main() {
  for (final enabled in [false, true]) {
    testWidgets('a damaged last album track respects continuation=$enabled', (
      tester,
    ) async {
      final engine = InterfaceAudioEngine();
      final original = engine.onOpen!;
      engine.onOpen = (source) async {
        if (source == sampleTracks[1].source) {
          throw AudioEngineFailure.unsupportedFormat;
        }
        await original(source);
      };
      final container = interfaceContainer(engine: engine);
      addTearDown(container.dispose);
      final playback = container.read(playbackProvider.notifier);
      playback.setContinueAfterAlbum(enabled);
      playback.open(sampleTracks.take(2), sampleTracks.first);
      await tester.pump();
      engine.completeTrack();
      await tester.pump();
      final state = container.read(playbackProvider);
      expect(state.current?.id, enabled ? 't3' : 't2');
      expect(state.playing, enabled);
      expect(
        state.failure,
        enabled ? null : AudioEngineFailure.unsupportedFormat,
      );
      expect(state.skippedCount, 1);
      expect(engine.openedSources, [
        sampleTracks.first.source,
        sampleTracks[1].source,
        if (enabled) sampleTracks[2].source,
      ]);
    });
  }

  for (final repeat in [PlaybackRepeatMode.queue, PlaybackRepeatMode.one]) {
    testWidgets(
      'a playable queued occurrence takes priority over library continuation with $repeat',
      (tester) async {
        final engine = InterfaceAudioEngine();
        final original = engine.onOpen!;
        engine.onOpen = (source) async {
          if (source == sampleTracks[1].source) {
            throw AudioEngineFailure.sourceUnavailable;
          }
          await original(source);
        };
        final container = interfaceContainer(engine: engine);
        addTearDown(container.dispose);
        final playback = container.read(playbackProvider.notifier);
        for (var i = 0; i < repeat.index; i++) {
          playback.cycleRepeat();
        }
        playback.open(sampleTracks.take(2), sampleTracks[1]);
        await tester.pump();
        expect(container.read(playbackProvider).queue, ['t1', 't2']);
        expect(container.read(playbackProvider).current?.id, 't1');
        expect(container.read(playbackProvider).playing, isTrue);
        expect(engine.openedSources, [
          sampleTracks[1].source,
          sampleTracks.first.source,
        ]);
      },
    );
  }

  for (final repeat in PlaybackRepeatMode.values) {
    testWidgets(
      'library recovery tries each failed occurrence and new candidate once with $repeat',
      (tester) async {
        final engine = InterfaceAudioEngine();
        engine.onOpen = (_) async => throw AudioEngineFailure.unsupportedFormat;
        final container = interfaceContainer(engine: engine);
        addTearDown(container.dispose);
        final playback = container.read(playbackProvider.notifier);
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
          ...sampleTracks.map((t) => t.source),
        ]);
        final state = container.read(playbackProvider);
        expect(state.skippedCount, 9);
        expect(state.failure, AudioEngineFailure.unsupportedFormat);
        expect(state.playing, isFalse);
        expect(state.isOpening, isFalse);
        await tester.pump();
        expect(engine.openedSources, hasLength(9));
      },
    );

    testWidgets(
      'an exhausted failed queue can recover to a valid library track with $repeat',
      (tester) async {
        final engine = InterfaceAudioEngine();
        final original = engine.onOpen!;
        engine.onOpen = (source) async {
          if (sampleTracks.take(2).any((t) => t.source == source)) {
            throw AudioEngineFailure.unsupportedFormat;
          }
          await original(source);
        };
        final container = interfaceContainer(engine: engine);
        addTearDown(container.dispose);
        final playback = container.read(playbackProvider.notifier);
        for (var i = 0; i < repeat.index; i++) {
          playback.cycleRepeat();
        }
        playback.open(sampleTracks.take(2), sampleTracks.first);
        await tester.pump();
        final state = container.read(playbackProvider);
        expect(state.queue, ['t1', 't2', 't3']);
        expect(state.current?.id, 't3');
        expect(state.playing, isTrue);
        expect(state.failure, isNull);
        expect(state.skippedCount, 2);
        expect(state.repeat, repeat);
        expect(engine.openedSources, sampleTracks.take(3).map((t) => t.source));
      },
    );
  }

  testWidgets('output failures stop without extending the queue', (
    tester,
  ) async {
    final engine = InterfaceAudioEngine();
    engine.onOpen = (_) async => throw AudioEngineFailure.outputUnavailable;
    final container = interfaceContainer(engine: engine);
    addTearDown(container.dispose);
    final playback = container.read(playbackProvider.notifier);
    playback.open(sampleTracks.take(2), sampleTracks[1]);
    await tester.pump();
    expect(container.read(playbackProvider).queue, ['t1', 't2']);
    expect(
      container.read(playbackProvider).failure,
      AudioEngineFailure.outputUnavailable,
    );
    expect(engine.openedSources, [sampleTracks[1].source]);
  });

  testWidgets('a paused selection does not automatically extend the queue', (
    tester,
  ) async {
    final engine = InterfaceAudioEngine();
    final original = engine.onOpen!;
    engine.onOpen = (source) async {
      if (source == sampleTracks[1].source) {
        throw AudioEngineFailure.unsupportedFormat;
      }
      await original(source);
    };
    final container = interfaceContainer(engine: engine);
    addTearDown(container.dispose);
    final playback = container.read(playbackProvider.notifier);
    playback.open(sampleTracks.take(2), sampleTracks.first);
    await tester.pump();
    playback.togglePlay();
    await tester.pump();
    playback.skip(1);
    await tester.pump();
    expect(container.read(playbackProvider).queue, ['t1', 't2']);
    expect(container.read(playbackProvider).playing, isFalse);
    expect(
      container.read(playbackProvider).failure,
      AudioEngineFailure.unsupportedFormat,
    );
    expect(engine.openedSources, [
      sampleTracks.first.source,
      sampleTracks[1].source,
    ]);
  });

  testWidgets('library recovery is bounded by its initial candidate snapshot', (
    tester,
  ) async {
    final engine = InterfaceAudioEngine();
    final library = _GrowingLibrary();
    final container = ProviderContainer(
      overrides: [
        libraryProvider.overrideWith(() => library),
        audioEngineFactoryProvider.overrideWithValue(() => engine),
      ],
    );
    addTearDown(container.dispose);
    engine.onOpen = (source) async {
      if (source == sampleTracks[1].source) library.addTrack(sampleTracks[3]);
      throw AudioEngineFailure.unsupportedFormat;
    };
    container
        .read(playbackProvider.notifier)
        .open(sampleTracks.take(1), sampleTracks.first);
    await tester.pump();
    expect(container.read(libraryProvider).tracks, hasLength(4));
    expect(engine.openedSources, sampleTracks.take(3).map((t) => t.source));
    expect(container.read(playbackProvider).playing, isFalse);
    expect(
      container.read(playbackProvider).failure,
      AudioEngineFailure.unsupportedFormat,
    );
  });

  testWidgets('a superseded failed open cannot trigger library continuation', (
    tester,
  ) async {
    final pending = Completer<void>();
    final engine = InterfaceAudioEngine();
    final original = engine.onOpen!;
    engine.onOpen = (source) async {
      if (source == sampleTracks[1].source) {
        await pending.future;
        throw AudioEngineFailure.unsupportedFormat;
      }
      await original(source);
    };
    final container = interfaceContainer(engine: engine);
    addTearDown(container.dispose);
    final playback = container.read(playbackProvider.notifier);
    playback.open(sampleTracks.take(2), sampleTracks[1]);
    await tester.pump();
    playback.open([sampleTracks[4]], sampleTracks[4]);
    pending.complete();
    await tester.pump();
    expect(container.read(playbackProvider).queue, ['t5']);
    expect(container.read(playbackProvider).current?.id, 't5');
    expect(container.read(playbackProvider).playing, isTrue);
    expect(engine.openedSources, [
      sampleTracks[1].source,
      sampleTracks[4].source,
    ]);
  });

  for (final playing in [false, true]) {
    for (final seconds in [0, 1, 3, 4]) {
      testWidgets(
        'Previous restarts the first occurrence at $seconds seconds, playing=$playing',
        (tester) async {
          final engine = InterfaceAudioEngine();
          final container = interfaceContainer(engine: engine);
          addTearDown(container.dispose);
          final playback = container.read(playbackProvider.notifier);
          playback.open(sampleTracks.take(2), sampleTracks.first);
          await tester.pump();
          if (!playing) {
            playback.togglePlay();
            await tester.pump();
          }
          playback.seek(seconds);
          await tester.pump();
          final before = container.read(playbackProvider);
          playback.skip(-1);
          await tester.pump();
          expect(container.read(playbackPositionProvider), 0);
          expect(
            container.read(playbackProvider).currentEntry?.id,
            before.currentEntry?.id,
          );
          expect(container.read(playbackProvider).playing, playing);
          expect(
            identical(container.read(playbackProvider).entries, before.entries),
            isTrue,
          );
          expect(engine.openedSources, hasLength(1));
        },
      );
    }
  }
}
