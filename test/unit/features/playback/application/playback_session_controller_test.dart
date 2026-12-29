import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/audio/audio_engine_failure.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/equalizer/application/equalizer_controller.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/playback/application/playback_progress.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';

import '../../../../support/interface_harness.dart';
import '../../../../support/library_fixture.dart';

void main() {
  late ProviderContainer container;
  late InterfaceAudioEngine engine;
  late PlaybackSessionController playback;
  setUp(() {
    engine = InterfaceAudioEngine();
    container = interfaceContainer(engine: engine);
    playback = container.read(playbackProvider.notifier);
  });
  tearDown(() => container.dispose());

  testWidgets('an empty session has safe commands and no engine allocation', (
    tester,
  ) async {
    expect(playback.retry(), isFalse);
    expect(playback.resumeLast(), isFalse);
    playback.togglePlay();
    playback.seek(10);
    playback.skip(1);
    playback.selectQueue(0);
    playback.removeQueue(0);
    playback.toggleShuffle();
    expect(playback.previewAdjacent(1), isNull);
    expect(container.read(playbackPositionProvider), 0);
    expect(container.read(playbackDurationProvider), 0);
    expect(container.read(playbackProvider).hasNext, isFalse);
    expect(engine.commands, isEmpty);
    playback.enqueue(sampleTracks.first);
    expect(container.read(playbackProvider).current?.id, 't1');
    expect(container.read(playbackProvider).playing, isFalse);
    playback.togglePlay();
    await tester.pump();
    expect(engine.commands, ['open', 'play']);
  });

  testWidgets('opening validates the source and selected occurrence', (
    tester,
  ) async {
    const unavailable = Track('missing', 'Missing', '', '', '', 10, 0);
    expect(playback.open([unavailable], unavailable), isFalse);
    expect(playback.open([], sampleTracks.first), isFalse);
    expect(
      playback.open(sampleTracks, sampleTracks.first, selectedIndex: 1),
      isFalse,
    );
    expect(
      container.read(playbackProvider).failure,
      AudioEngineFailure.sourceUnavailable,
    );
    expect(engine.commands, isEmpty);
    expect(playback.open(sampleTracks, sampleTracks.first), isTrue);
    await tester.pump();
    expect(container.read(playbackProvider).failure, isNull);
    expect(container.read(playbackProvider).playing, isTrue);
    expect(container.read(libraryProvider).lastPlayed?.id, 't1');
    expect(container.read(playbackDurationProvider), 224);
    expect(engine.openedSources, [sampleTracks.first.source]);
  });

  testWidgets(
    'resuming a paused song retains position and listening progress',
    (tester) async {
      playback.open(sampleTracks, sampleTracks.first);
      await tester.pump();
      for (var second = 1; second <= 4; second++) {
        engine.positionState.update(Duration(seconds: second));
        await tester.pump();
      }
      playback.togglePlay();
      await tester.pump();
      final commands = engine.commands.length;
      expect(playback.resumeLast(), isTrue);
      await tester.pump();
      expect(engine.commands.skip(commands), ['play']);
      expect(container.read(playbackPositionProvider), 4);
      for (var second = 5; second <= 10; second++) {
        engine.positionState.update(Duration(seconds: second));
        await tester.pump();
      }
      expect(container.read(libraryProvider).history, ['t1']);
      expect(playback.resumeLast(), isTrue);
      await tester.pump();
      expect(engine.openedSources, hasLength(1));
    },
  );

  testWidgets('resuming a remembered song rebuilds its album queue', (
    tester,
  ) async {
    container.read(libraryProvider.notifier).remember('t2');
    expect(playback.resumeLast(), isTrue);
    await tester.pump();
    expect(container.read(playbackProvider).queue, ['t1', 't2']);
    expect(container.read(playbackProvider).current?.id, 't2');
  });

  testWidgets(
    'retry reopens at the paused position while preserving queue modes',
    (tester) async {
      playback.open(sampleTracks, sampleTracks[2]);
      await tester.pump();
      playback.seek(41);
      await tester.pump();
      playback.cycleRepeat();
      playback.toggleShuffle();
      final before = container.read(playbackProvider);
      engine.emitFailure(AudioEngineFailure.outputUnavailable);
      await tester.pump();
      playback.togglePlay();
      playback.seek(90);
      final commandCount = engine.commands.length;
      expect(playback.retry(), isTrue);
      await tester.pump();
      final after = container.read(playbackProvider);
      expect(engine.commands.skip(commandCount), ['open', 'seek', 'play']);
      expect(identical(after.entries, before.entries), isTrue);
      expect(identical(after.orderedEntries, before.orderedEntries), isTrue);
      expect(after.currentEntry?.id, before.currentEntry?.id);
      expect(after.shuffle, isTrue);
      expect(after.repeat, PlaybackRepeatMode.queue);
      expect(after.failure, isNull);
      expect(after.playing, isTrue);
      expect(container.read(playbackPositionProvider), 41);
    },
  );

  testWidgets(
    'failed opens stop playback and can be retried from the same queue',
    (tester) async {
      playback.setContinueAfterAlbum(false);
      engine.onOpen = (_) async => throw AudioEngineFailure.sourceUnavailable;
      playback.open(sampleTracks.take(1), sampleTracks.first);
      await tester.pump();
      expect(
        container.read(playbackProvider).failure,
        AudioEngineFailure.sourceUnavailable,
      );
      expect(container.read(playbackProvider).playing, isFalse);
      expect(engine.commands, ['open', 'pause']);
      engine.onOpen = (_) async => engine.positionState.update(Duration.zero);
      playback.retry();
      await tester.pump();
      expect(container.read(playbackProvider).failure, isNull);
      expect(container.read(playbackProvider).playing, isTrue);
    },
  );

  testWidgets('removing the active duplicate opens its successor paused', (
    tester,
  ) async {
    playback.open(
      [sampleTracks.first, sampleTracks.first, sampleTracks[1]],
      sampleTracks.first,
      selectedIndex: 1,
    );
    await tester.pump();
    playback.seek(31);
    await tester.pump();
    final active = container.read(playbackProvider).currentEntry!.id;
    playback.moveQueue(1, 2);
    expect(container.read(playbackProvider).currentEntry!.id, active);
    expect(container.read(playbackPositionProvider), 31);
    playback.removeQueue(0);
    expect(container.read(playbackProvider).currentEntry!.id, active);
    playback.removeQueue(1);
    await tester.pump();
    expect(container.read(playbackProvider).current?.id, 't2');
    expect(container.read(playbackProvider).playing, isFalse);
    expect(container.read(playbackPositionProvider), 0);
    playback.removeQueue(0);
    await tester.pump();
    expect(container.read(playbackProvider).current, isNull);
    expect(container.read(libraryProvider).tracks, hasLength(8));
    expect(engine.intent.value, isFalse);
  });

  testWidgets('play-next and reorder survive restoring canonical queue order', (
    tester,
  ) async {
    playback.open(sampleTracks.take(3), sampleTracks.first);
    await tester.pump();
    playback.toggleShuffle();
    playback.enqueue(sampleTracks[3], next: true);
    playback.enqueue(sampleTracks[4]);
    expect(container.read(playbackProvider).entries[1].trackId, 't4');
    playback.toggleShuffle();
    expect(container.read(playbackProvider).queue, [
      't1',
      't4',
      't2',
      't3',
      't5',
    ]);
    playback.moveQueue(4, 1);
    playback.moveQueue(0, 2);
    expect(container.read(playbackProvider).queue, [
      't5',
      't4',
      't1',
      't2',
      't3',
    ]);
    expect(container.read(playbackProvider).current?.id, 't1');
    final before = container.read(playbackProvider);
    for (final move in [(-1, 0), (0, -1), (5, 0), (0, 5), (0, 0)]) {
      playback.moveQueue(move.$1, move.$2);
    }
    playback.selectQueue(-1);
    playback.selectQueue(5);
    playback.removeQueue(-1);
    playback.removeQueue(5);
    expect(identical(container.read(playbackProvider), before), isTrue);
  });

  testWidgets(
    'manual skips respect boundaries and previous restarts after three seconds',
    (tester) async {
      playback.open(sampleTracks.take(2), sampleTracks.first);
      await tester.pump();
      playback.skip(-1, restartCurrent: false);
      expect(container.read(playbackProvider).current?.id, 't1');
      playback.seek(30);
      await tester.pump();
      playback.skip(-1);
      await tester.pump();
      expect(container.read(playbackPositionProvider), 0);
      playback.skip(1);
      await tester.pump();
      playback.seek(25);
      await tester.pump();
      playback.skip(1);
      expect(container.read(playbackProvider).current?.id, 't2');
      expect(container.read(playbackPositionProvider), 25);
      playback.seek(-1);
      await tester.pump();
      expect(container.read(playbackPositionProvider), 0);
      playback.seek(999);
      await tester.pump();
      expect(container.read(playbackPositionProvider), 198);
    },
  );

  testWidgets('natural completion continues with an unqueued library track', (
    tester,
  ) async {
    playback.open(sampleTracks.take(2), sampleTracks[1]);
    await tester.pump();
    engine.completeTrack();
    await tester.pump();
    expect(container.read(playbackProvider).queue, ['t1', 't2', 't3']);
    expect(container.read(playbackProvider).current?.id, 't3');
    expect(container.read(playbackProvider).playing, isTrue);
    playback.setContinueAfterAlbum(false);
    engine.completeTrack();
    await tester.pump();
    expect(container.read(playbackProvider).playing, isFalse);
    expect(container.read(playbackProvider).current?.id, 't3');
  });

  testWidgets('repeat-one and repeat-queue take priority over continuation', (
    tester,
  ) async {
    playback.open(sampleTracks.take(2), sampleTracks[1]);
    await tester.pump();
    playback.cycleRepeat();
    expect(container.read(playbackProvider).hasNext, isTrue);
    expect(playback.previewAdjacent(1)?.id, 't1');
    engine.completeTrack();
    await tester.pump();
    expect(container.read(playbackProvider).current?.id, 't1');
    playback.cycleRepeat();
    engine.completeTrack();
    await tester.pump();
    expect(container.read(playbackProvider).current?.id, 't1');
    expect(container.read(playbackProvider).playing, isTrue);
    playback.cycleRepeat();
    expect(container.read(playbackProvider).repeat, PlaybackRepeatMode.off);
  });

  testWidgets(
    'previewing a shuffled wrap matches playback and changes no history',
    (tester) async {
      final seeded = container;
      final session = playback;
      session.open(sampleTracks, sampleTracks.last);
      await tester.pump();
      session.cycleRepeat();
      session.toggleShuffle();
      final before = seeded.read(playbackProvider);
      final library = seeded.read(libraryProvider);
      final preview = session.previewAdjacent(1)!;
      expect(preview.id, isNot('t8'));
      expect(session.previewAdjacent(1)?.id, preview.id);
      expect(session.previewAdjacent(2), isNull);
      expect(identical(seeded.read(playbackProvider), before), isTrue);
      expect(identical(seeded.read(libraryProvider), library), isTrue);
      session.skip(1);
      await tester.pump();
      expect(seeded.read(playbackProvider).current?.id, preview.id);
      expect(
        seeded.read(playbackProvider).entries.map((e) => e.id),
        unorderedEquals(before.orderedEntries.map((e) => e.id)),
      );
      session.selectQueue(7);
      await tester.pump();
      session.previewAdjacent(1);
      session.removeQueue(0);
      final next = session.previewAdjacent(1)!;
      session.skip(1);
      await tester.pump();
      expect(seeded.read(playbackProvider).current?.id, next.id);
    },
  );

  testWidgets(
    'history counts listening across pauses and seeks without rebuilding collections',
    (tester) async {
      playback.open(sampleTracks, sampleTracks.first);
      await tester.pump();
      final library = container.read(libraryProvider);
      final eq = container.read(equalizerProvider);
      final session = container.read(playbackProvider);
      for (var second = 1; second <= 4; second++) {
        engine.positionState.update(Duration(seconds: second));
        await tester.pump();
      }
      expect(identical(container.read(playbackProvider), session), isTrue);
      expect(identical(container.read(libraryProvider), library), isTrue);
      expect(identical(container.read(equalizerProvider), eq), isTrue);
      playback.togglePlay();
      await tester.pump();
      playback.seek(100);
      await tester.pump();
      playback.togglePlay();
      await tester.pump();
      for (var second = 101; second <= 106; second++) {
        engine.positionState.update(Duration(seconds: second));
        await tester.pump();
      }
      expect(container.read(libraryProvider).history, ['t1']);
      playback.selectQueue(1);
      await tester.pump();
      for (var second = 1; second <= 9; second++) {
        engine.positionState.update(Duration(seconds: second));
        await tester.pump();
      }
      expect(container.read(libraryProvider).history, ['t1']);
      engine.positionState.update(const Duration(seconds: 10));
      await tester.pump();
      expect(container.read(libraryProvider).history, ['t2', 't1']);
    },
  );

  testWidgets(
    'clearing while open is pending prevents late autoplay and remembering',
    (tester) async {
      final pending = Completer<void>();
      engine.onOpen = (_) => pending.future;
      playback.open(sampleTracks, sampleTracks.first);
      await tester.pump();
      playback.clear();
      pending.complete();
      await tester.pump();
      expect(engine.commands, ['open', 'pause']);
      expect(container.read(playbackProvider).current, isNull);
      expect(container.read(playbackPositionProvider), 0);
      expect(container.read(libraryProvider).lastPlayed, isNull);
      engine.completeTrack();
      await tester.pump();
      expect(container.read(playbackProvider).entries, isEmpty);
    },
  );

  testWidgets(
    'a later selection wins over a source that finishes opening late',
    (tester) async {
      final pending = Completer<void>();
      engine.onOpen = (source) async {
        if (source == sampleTracks.first.source) await pending.future;
      };
      playback.open(sampleTracks, sampleTracks.first);
      await tester.pump();
      playback.selectQueue(1);
      pending.complete();
      await tester.pump();
      expect(engine.commands, ['open', 'open', 'play']);
      expect(container.read(playbackProvider).current?.id, 't2');
      expect(container.read(libraryProvider).lastPlayed?.id, 't2');
      expect(container.read(playbackProvider).playing, isTrue);
    },
  );
}
