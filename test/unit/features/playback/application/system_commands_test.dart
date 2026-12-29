import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/app/audio_engine_provider.dart';
import 'package:musixflow/core/audio/audio_engine_failure.dart';
import 'package:musixflow/core/audio/system_controls.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';

import '../../../../support/interface_harness.dart';
import '../../../../support/library_fixture.dart';

void main() {
  late ProviderContainer container;
  late InterfaceAudioEngine engine;
  late PlaybackSessionController playback;
  late StreamController<void> disconnections;
  setUp(() {
    engine = InterfaceAudioEngine();
    disconnections = StreamController.broadcast();
    addTearDown(disconnections.close);
    container = interfaceContainer(
      engine: engine,
      overrides: [
        audioDisconnectionsProvider.overrideWithValue(disconnections.stream),
      ],
    );
    addTearDown(container.dispose);
    playback = container.read(playbackProvider.notifier);
  });

  PlaybackSessionState state() => container.read(playbackProvider);

  Future<void> send(WidgetTester tester, SystemCommand command) async {
    engine.sendSystemCommand(command);
    await tester.pump();
  }

  testWidgets('play and pause are applied once, by the engine', (tester) async {
    playback.open(sampleTracks, sampleTracks.first);
    await tester.pump();
    final commands = engine.commands.length;

    await send(tester, SystemCommand.pause);
    expect(state().playing, isFalse);
    await send(tester, SystemCommand.play);
    expect(state().playing, isTrue);
    expect(engine.commands, hasLength(commands));
  });

  testWidgets('next and previous follow the policies of the interface', (
    tester,
  ) async {
    playback.open(sampleTracks, sampleTracks.first);
    await tester.pump();

    await send(tester, SystemCommand.next);
    expect(state().current?.id, sampleTracks[1].id);
    expect(state().playing, isTrue);

    engine.positionState.update(const Duration(seconds: 5));
    await tester.pump();
    await send(tester, SystemCommand.previous);
    expect(state().current?.id, sampleTracks[1].id);
    expect(engine.soughtPositions, [Duration.zero]);

    await send(tester, SystemCommand.pause);
    await send(tester, SystemCommand.previous);
    expect(state().current?.id, sampleTracks.first.id);
    expect(state().playing, isFalse);
  });

  testWidgets('a call while a track opens leaves it paused', (tester) async {
    final opening = Completer<void>();
    final open = engine.onOpen!;
    engine.onOpen = (source) async {
      await opening.future;
      await open(source);
    };
    playback.open(sampleTracks, sampleTracks.first);
    await tester.pump();
    await send(tester, SystemCommand.pause);
    opening.complete();
    await tester.pump();

    expect(state().isOpening, isFalse);
    expect(state().playing, isFalse);
    expect(engine.commands, isNot(contains('play')));
  });

  testWidgets('headphones disconnected during a call cancel the resumption', (
    tester,
  ) async {
    playback.open(sampleTracks, sampleTracks.first);
    await tester.pump();
    disconnections.add(null);
    await tester.pump();
    expect(engine.commands, ['open', 'play'], reason: 'the engine pauses');

    await send(tester, SystemCommand.pause);
    disconnections.add(null);
    await tester.pump();
    expect(engine.commands, ['open', 'play', 'pause']);
  });

  for (final (presses, playing) in [(1, false), (2, true), (3, false)]) {
    for (final skips in [false, true]) {
      testWidgets('$presses presses of a single button while a track '
          '${skips ? 'changes' : 'opens'} leave playing: $playing', (
        tester,
      ) async {
        if (skips) {
          playback.open(sampleTracks, sampleTracks.first);
          await tester.pump();
        }
        final opening = Completer<void>(), loading = Completer<void>();
        final open = engine.onOpen!;
        engine.onOpen = (source) async {
          await opening.future;
          await open(source);
          await loading.future;
        };
        skips
            ? playback.skip(1)
            : playback.open(sampleTracks, sampleTracks.first);
        await tester.pump();
        // The real engine pauses first and then loads the source.
        opening.complete();
        await tester.pump();
        for (var press = 0; press < presses; press++) {
          await send(tester, SystemCommand.togglePlay);
        }
        loading.complete();
        await tester.pump();

        expect(state().isOpening, isFalse);
        expect(state().playing, playing);
        expect(engine.intent.value, playing);
      });
    }
  }

  testWidgets('a single button pauses and resumes the open track', (
    tester,
  ) async {
    playback.open(sampleTracks, sampleTracks.first);
    await tester.pump();
    final commands = engine.commands.length;

    await send(tester, SystemCommand.togglePlay);
    expect(state().playing, isFalse);
    await send(tester, SystemCommand.togglePlay);
    expect(state().playing, isTrue);
    expect(engine.commands, hasLength(commands));
  });

  testWidgets('a failure after a pause does not start another track', (
    tester,
  ) async {
    playback.open(sampleTracks, sampleTracks.first);
    await tester.pump();
    await send(tester, SystemCommand.pause);
    engine.emitFailure(AudioEngineFailure.sourceUnavailable);
    await tester.pump();

    expect(state().current?.id, sampleTracks[1].id);
    expect(state().playing, isFalse);
  });

  testWidgets('play retries a track that failed', (tester) async {
    playback.open(sampleTracks, sampleTracks.first);
    await tester.pump();
    engine.emitFailure(AudioEngineFailure.outputUnavailable);
    await tester.pump();
    expect(state().failure, isNotNull);

    await send(tester, SystemCommand.play);
    expect(state().failure, isNull);
    expect(state().playing, isTrue);
    expect(engine.openedSources, [
      sampleTracks.first.source,
      sampleTracks.first.source,
    ]);
  });

  testWidgets('play opens the entry selected when a scan removed the current '
      'one', (tester) async {
    playback.open(sampleTracks, sampleTracks.first);
    await tester.pump();
    container
        .read(libraryProvider.notifier)
        .replaceTracks(sampleTracks.skip(1).toList());
    await tester.pump();
    expect(state().playing, isFalse);

    await send(tester, SystemCommand.play);
    expect(engine.openedSources.last, sampleTracks[1].source);
    expect(state().playing, isTrue);
  });

  testWidgets('commands after clearing the queue do nothing', (tester) async {
    playback.open(sampleTracks, sampleTracks.first);
    await tester.pump();
    playback.clear();
    await tester.pump();
    for (final command in SystemCommand.values) {
      await send(tester, command);
    }
    expect(engine.openedSources, hasLength(1));
    expect(state().current, isNull);
  });
}
