import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/app/audio_engine_provider.dart';
import 'package:musixflow/core/audio/audio_engine_failure.dart';
import 'package:musixflow/features/playback/application/playback_controller.dart';
import 'package:musixflow/features/playback/application/playback_state.dart';

import '../../../../support/fake_audio_engine.dart';

void main() {
  test(
    'a new successful open restores playback after a source failure',
    () async {
      final engine = FakeAudioEngine();
      final container = _createContainer(engine);
      final controller = container.read(playbackControllerProvider.notifier);
      await controller.open(Uri.file('/music/first.flac'));
      engine.onOpen = (source) async {
        throw AudioEngineFailure.sourceUnavailable;
      };
      await Future.wait([
        controller.open(Uri.parse('content://media/external/audio/media/2')),
        controller.play(),
      ]);

      engine.onOpen = null;
      final replacement = Uri.file('/music/replacement.flac');
      await Future.wait([controller.open(replacement), controller.play()]);

      expect(engine.commands, ['open', 'open', 'open', 'play']);
      expect(container.read(playbackControllerProvider).source, replacement);
      expect(container.read(playbackControllerProvider).failure, isNull);
    },
  );

  for (final failure in [
    AudioEngineFailure.unsupportedFormat,
    AudioEngineFailure.outputUnavailable,
  ]) {
    test(
      '${failure.name} events block playback after open is accepted',
      () async {
        final engine = FakeAudioEngine();
        final release = Completer<void>();
        engine.onOpen = (source) {
          engine.emitFailure(failure);
          return release.future;
        };
        final container = _createContainer(engine);
        final controller = container.read(playbackControllerProvider.notifier);
        final opening = controller.open(Uri.file('/music/track.flac'));
        final playing = controller.play();

        await _waitForState(container, (state) => state.failure == failure);
        release.complete();
        await Future.wait([opening, playing]);

        expect(engine.commands, ['open']);
        expect(container.read(playbackControllerProvider).failure, failure);
      },
    );
  }

  test(
    'a source failure survives controller recreation and still permits pause',
    () async {
      final engine = FakeAudioEngine();
      final container = _createContainer(engine);
      final original = container.read(playbackControllerProvider.notifier);
      await original.open(Uri.file('/music/first.flac'));
      engine.onOpen = (source) async {
        throw AudioEngineFailure.sourceUnavailable;
      };
      await original.open(Uri.file('/music/denied.flac'));

      container.invalidate(playbackControllerProvider);
      final recreated = container.read(playbackControllerProvider.notifier);
      await Future.wait([
        recreated.play(),
        recreated.seek(const Duration(seconds: 10)),
        recreated.pause(),
      ]);

      expect(engine.commands, ['open', 'open', 'pause']);
      expect(engine.soughtPositions, isEmpty);
    },
  );

  test('a failed open cannot replay the previously accepted source', () async {
    final engine = FakeAudioEngine();
    final container = _createContainer(engine);
    final controller = container.read(playbackControllerProvider.notifier);
    final firstSource = Uri.file('/music/first.flac');
    final deniedSource = Uri.parse('content://media/external/audio/media/2');
    await controller.open(firstSource);
    engine.onPlay = () async {
      engine.intent.update(true);
    };
    engine.onOpen = (source) async {
      throw AudioEngineFailure.sourceUnavailable;
    };

    await Future.wait([controller.open(deniedSource), controller.play()]);

    expect(engine.commands, ['open', 'open']);
    expect(engine.intent.value, isFalse);
    expect(container.read(playbackControllerProvider).source, firstSource);
    expect(
      container.read(playbackControllerProvider).failure,
      AudioEngineFailure.sourceUnavailable,
    );
  });

  test(
    'a queued successful open clears the previous command failure',
    () async {
      final engine = FakeAudioEngine()
        ..onPlay = () async {
          throw AudioEngineFailure.operationFailed;
        };
      final container = _createContainer(engine);
      final controller = container.read(playbackControllerProvider.notifier);
      final source = Uri.file('/music/retry.flac');

      await Future.wait([controller.play(), controller.open(source)]);

      expect(engine.commands, ['play', 'open']);
      expect(container.read(playbackControllerProvider).source, source);
      expect(container.read(playbackControllerProvider).failure, isNull);
    },
  );

  test(
    'does not turn programming errors in the factory into playback state',
    () {
      final container = ProviderContainer.test(
        retry: (count, error) => null,
        overrides: [
          audioEngineFactoryProvider.overrideWithValue(() {
            throw StateError('Invalid factory implementation');
          }),
        ],
      );

      expect(
        () => container.read(playbackControllerProvider),
        throwsA(isA<ProviderException>()),
      );
    },
  );

  test('exposes an expected engine initialization failure as state', () async {
    final container = ProviderContainer.test(
      retry: (count, error) => null,
      overrides: [
        audioEngineFactoryProvider.overrideWithValue(() {
          throw AudioEngineFailure.initializationFailed;
        }),
      ],
    );

    expect(
      container.read(playbackControllerProvider).failure,
      AudioEngineFailure.initializationFailed,
    );

    await container.read(playbackControllerProvider.notifier).play();
    expect(
      container.read(playbackControllerProvider).failure,
      AudioEngineFailure.initializationFailed,
    );
  });

  test('recovers when a failed engine factory is replaced', () async {
    final container = ProviderContainer.test(
      retry: (count, error) => null,
      overrides: [
        audioEngineFactoryProvider.overrideWithValue(() {
          throw AudioEngineFailure.initializationFailed;
        }),
      ],
    );
    expect(
      container.read(playbackControllerProvider).failure,
      AudioEngineFailure.initializationFailed,
    );

    final engine = FakeAudioEngine();
    container.updateOverrides([
      audioEngineFactoryProvider.overrideWithValue(() => engine),
    ]);
    await container.read(playbackControllerProvider.notifier).play();

    expect(engine.commands, ['play']);
    expect(container.read(playbackControllerProvider).failure, isNull);
  });

  test(
    'a recreated controller shares pending work on the same engine',
    () async {
      final engine = FakeAudioEngine();
      final started = Completer<void>();
      final release = Completer<void>();
      engine.onOpen = (source) {
        started.complete();
        return release.future;
      };
      final container = _createContainer(engine);
      final original = container.read(playbackControllerProvider.notifier);
      final opening = original.open(Uri.file('/music/track.flac'));
      await started.future;

      container.invalidate(playbackControllerProvider);
      final recreated = container.read(playbackControllerProvider.notifier);
      final playing = recreated.play();
      await container.pump();

      try {
        expect(engine.commands, ['open']);
      } finally {
        release.complete();
        await Future.wait([opening, playing]);
      }
      expect(engine.commands, ['open', 'play']);
    },
  );

  test('starts idle and receives the current engine state', () async {
    final engine = FakeAudioEngine();
    engine.intent.update(true);
    engine.positionState.update(const Duration(seconds: 12));
    engine.durationState.update(const Duration(minutes: 3));
    final container = _createContainer(engine);

    expect(container.read(playbackControllerProvider), const PlaybackState());
    final snapshot = await _waitForState(
      container,
      (state) =>
          state.playWhenReady && state.duration == const Duration(minutes: 3),
    );

    expect(snapshot.position, const Duration(seconds: 12));
    expect(snapshot.source, isNull);
    expect(snapshot.failure, isNull);
  });

  test('updates position, duration, and intent independently', () async {
    final engine = FakeAudioEngine();
    final container = _createContainer(engine);
    final original = container.read(playbackControllerProvider);

    engine.durationState.update(const Duration(minutes: 2));
    engine.positionState.update(const Duration(seconds: 30));
    engine.intent.update(true);
    final snapshot = await _waitForState(
      container,
      (state) =>
          state.playWhenReady && state.position == const Duration(seconds: 30),
    );

    expect(snapshot.progress, 0.25);
    expect(original, const PlaybackState());

    engine.durationState.update(Duration.zero);
    final unknown = await _waitForState(
      container,
      (state) => state.duration == Duration.zero,
    );
    expect(unknown.progress, isNull);
    expect(unknown.position, snapshot.position);
  });

  test('commands do not guess state before engine events arrive', () async {
    final engine = FakeAudioEngine();
    final container = _createContainer(engine);
    final controller = container.read(playbackControllerProvider.notifier);

    await controller.play();
    await controller.seek(const Duration(seconds: 15));

    expect(container.read(playbackControllerProvider).playWhenReady, isFalse);
    expect(container.read(playbackControllerProvider).position, Duration.zero);
    expect(engine.soughtPositions, [const Duration(seconds: 15)]);

    engine.intent.update(true);
    await _waitForState(container, (state) => state.playWhenReady);
    await controller.pause();
    expect(container.read(playbackControllerProvider).playWhenReady, isTrue);

    engine.intent.update(false);
    await _waitForState(container, (state) => !state.playWhenReady);
    expect(engine.commands, ['play', 'seek', 'pause']);
  });

  test(
    'listens before opening and keeps a failure after open succeeds',
    () async {
      final engine = FakeAudioEngine();
      final release = Completer<void>();
      engine.onOpen = (source) {
        expect(engine.hasAllListeners, isTrue);
        engine.emitFailure(AudioEngineFailure.unsupportedFormat);
        return release.future;
      };
      final container = _createContainer(engine);
      final controller = container.read(playbackControllerProvider.notifier);
      final source = Uri.file('/music/corrupt.flac');

      final opening = controller.open(source);
      final failed = await _waitForState(
        container,
        (state) => state.failure == AudioEngineFailure.unsupportedFormat,
      );

      expect(failed.isOpening, isTrue);
      expect(failed.source, isNull);
      release.complete();
      await opening;

      final snapshot = container.read(playbackControllerProvider);
      expect(snapshot.source, source);
      expect(snapshot.isOpening, isFalse);
      expect(snapshot.failure, AudioEngineFailure.unsupportedFormat);
    },
  );

  test('keeps the accepted source when a later open command fails', () async {
    final engine = FakeAudioEngine();
    final container = _createContainer(engine);
    final controller = container.read(playbackControllerProvider.notifier);
    final original = Uri.file('/music/original.flac');
    await controller.open(original);
    engine.onOpen = (source) async {
      throw AudioEngineFailure.sourceUnavailable;
    };

    await controller.open(Uri.file('/music/missing.flac'));

    final snapshot = container.read(playbackControllerProvider);
    expect(snapshot.source, original);
    expect(snapshot.isOpening, isFalse);
    expect(snapshot.failure, AudioEngineFailure.sourceUnavailable);
  });

  test('clears an old failure when a new open starts', () async {
    final engine = FakeAudioEngine();
    final container = _createContainer(engine);
    final controller = container.read(playbackControllerProvider.notifier);
    engine.emitFailure(AudioEngineFailure.operationFailed);
    await _waitForState(container, (state) => state.failure != null);
    final release = Completer<void>();
    engine.onOpen = (source) => release.future;

    final opening = controller.open(Uri.file('/music/retry.flac'));
    final snapshot = await _waitForState(container, (state) => state.isOpening);

    expect(snapshot.failure, isNull);
    expect(snapshot.progress, isNull);
    release.complete();
    await opening;
  });

  test('serializes open, play, and pause commands', () async {
    final engine = FakeAudioEngine();
    final started = Completer<void>();
    final release = Completer<void>();
    engine.onOpen = (source) {
      started.complete();
      return release.future;
    };
    final container = _createContainer(engine);
    final controller = container.read(playbackControllerProvider.notifier);

    final opening = controller.open(Uri.file('/music/track.flac'));
    await started.future;
    final playing = controller.play();
    final pausing = controller.pause();
    expect(engine.commands, ['open']);

    release.complete();
    await Future.wait([opening, playing, pausing]);

    expect(engine.commands, ['open', 'play', 'pause']);
  });

  test('opens consecutive sources in request order', () async {
    final engine = FakeAudioEngine();
    final firstSource = Uri.file('/music/first.flac');
    final secondSource = Uri.file('/music/second.flac');
    final firstStarted = Completer<void>();
    final secondStarted = Completer<void>();
    final firstRelease = Completer<void>();
    final secondRelease = Completer<void>();
    engine.onOpen = (source) {
      if (source == firstSource) {
        firstStarted.complete();
        return firstRelease.future;
      }
      secondStarted.complete();
      return secondRelease.future;
    };
    final container = _createContainer(engine);
    final controller = container.read(playbackControllerProvider.notifier);

    final first = controller.open(firstSource);
    await firstStarted.future;
    final second = controller.open(secondSource);
    expect(engine.openedSources, [firstSource]);

    firstRelease.complete();
    await secondStarted.future;
    expect(container.read(playbackControllerProvider).source, firstSource);
    expect(container.read(playbackControllerProvider).isOpening, isTrue);

    secondRelease.complete();
    await Future.wait([first, second]);
    expect(engine.openedSources, [firstSource, secondSource]);
    expect(container.read(playbackControllerProvider).source, secondSource);
  });

  test('skipping several songs opens only the last one', () async {
    final engine = FakeAudioEngine();
    final sources = [for (var i = 0; i < 4; i++) Uri.file('/music/$i.flac')];
    final started = Completer<void>();
    final release = Completer<void>();
    engine.onOpen = (source) async {
      if (source != sources.first) return;
      started.complete();
      await release.future;
    };
    final container = _createContainer(engine);
    final controller = container.read(playbackControllerProvider.notifier);

    final first = controller.open(sources.first);
    await started.future;
    final others = sources.skip(1).map(controller.open).toList();
    release.complete();
    await Future.wait([first, ...others]);

    expect(engine.openedSources, [sources.first, sources.last]);
    final state = container.read(playbackControllerProvider);
    expect((state.source, state.isOpening), (sources.last, false));
  });

  for (final hasFailed in [true, false]) {
    test('a skipped open keeps play and seek away from the previous source '
        '(failed: $hasFailed)', () async {
      final engine = FakeAudioEngine();
      final container = _createContainer(engine);
      final controller = container.read(playbackControllerProvider.notifier);
      await controller.open(Uri.file('/music/previous.flac'));
      if (hasFailed) {
        engine.emitFailure(AudioEngineFailure.outputUnavailable);
        await _waitForState(container, (state) => state.failure != null);
      }
      engine.commands.clear();

      await Future.wait([
        controller.open(Uri.file('/music/skipped.flac')),
        controller.play(),
        controller.seek(const Duration(seconds: 5)),
        controller.open(Uri.file('/music/last.flac')),
        controller.play(),
      ]);

      expect(engine.commands, ['open', 'play']);
      expect(engine.openedSources.last, Uri.file('/music/last.flac'));
    });
  }

  test('continues queued commands after an expected failure', () async {
    final engine = FakeAudioEngine()
      ..onPlay = () async {
        throw AudioEngineFailure.operationFailed;
      };
    final container = _createContainer(engine);
    final controller = container.read(playbackControllerProvider.notifier);

    await Future.wait([controller.play(), controller.pause()]);

    expect(engine.commands, ['play', 'pause']);
    expect(
      container.read(playbackControllerProvider).failure,
      AudioEngineFailure.operationFailed,
    );
  });

  test(
    'propagates programming errors and releases the command queue',
    () async {
      final error = StateError('Invalid command state');
      final engine = FakeAudioEngine()
        ..onPlay = () async {
          throw error;
        };
      final container = _createContainer(engine);
      final controller = container.read(playbackControllerProvider.notifier);

      final failed = expectLater(controller.play(), throwsA(same(error)));
      final pausing = controller.pause();
      await failed;
      await pausing;

      expect(engine.commands, ['play', 'pause']);
      expect(container.read(playbackControllerProvider).failure, isNull);
    },
  );

  test('handles typed stream errors and keeps listening for updates', () async {
    final engine = FakeAudioEngine();
    final container = _createContainer(engine);
    container.read(playbackControllerProvider);

    engine.positionState.addError(
      AudioEngineFailure.operationFailed,
      StackTrace.current,
    );
    await _waitForState(container, (state) => state.failure != null);
    engine.positionState.update(const Duration(seconds: 5));
    final snapshot = await _waitForState(
      container,
      (state) => state.position == const Duration(seconds: 5),
    );

    expect(snapshot.failure, AudioEngineFailure.operationFailed);
  });

  test(
    'reports unexpected stream errors without showing a domain failure',
    () async {
      final engine = FakeAudioEngine();
      final container = _createContainer(engine);
      container.read(playbackControllerProvider);
      final reported = _nextFlutterError();
      final error = StateError('Unexpected stream failure');
      final stackTrace = StackTrace.current;

      engine.positionState.addError(error, stackTrace);
      final details = await reported;

      expect(details.exception, same(error));
      expect(details.stack.toString(), stackTrace.toString());
      expect(container.read(playbackControllerProvider).failure, isNull);
    },
  );

  test(
    'reports failures from asynchronous subscription cancellation',
    () async {
      final engine = FakeAudioEngine();
      final error = StateError('Cancellation failed');
      final stackTrace = StackTrace.current;
      engine.positionState.onCancel = () =>
          Future<void>.error(error, stackTrace);
      final container = _createContainer(engine);
      container.read(playbackControllerProvider);
      final reported = _nextFlutterError();

      container.invalidate(playbackControllerProvider);
      final details = await reported;

      expect(details.exception, same(error));
      expect(details.stack.toString(), stackTrace.toString());
      expect(engine.hasListeners, isFalse);
      expect(engine.disposeCalls, 0);
    },
  );

  test('keeps listeners alive when the last screen listener closes', () async {
    final engine = FakeAudioEngine();
    final container = _createContainer(engine);
    final snapshots = <PlaybackState>[];
    final subscription = container.listen(
      playbackControllerProvider,
      (previous, next) => snapshots.add(next),
      fireImmediately: true,
    );

    subscription.close();
    await container.pump();

    expect(snapshots, [const PlaybackState()]);
    expect(engine.hasAllListeners, isTrue);
    expect(engine.disposeCalls, 0);
  });

  test(
    'closing the controller skips queued work and ignores late results',
    () async {
      final engine = FakeAudioEngine();
      final started = Completer<void>();
      final release = Completer<void>();
      engine.onOpen = (source) {
        started.complete();
        return release.future;
      };
      final container = _createContainer(engine);
      final controller = container.read(playbackControllerProvider.notifier);
      final opening = controller.open(Uri.file('/music/track.flac'));
      await started.future;
      final playing = controller.play();

      container.invalidate(playbackControllerProvider);
      await container.pump();
      expect(engine.hasListeners, isFalse);
      expect(engine.disposeCalls, 0);

      release.completeError(AudioEngineFailure.sourceUnavailable);
      await Future.wait([opening, playing]);

      expect(engine.commands, ['open']);
      expect(container.read(playbackControllerProvider), const PlaybackState());
    },
  );

  test(
    'container disposal releases the engine without late state updates',
    () async {
      final engine = FakeAudioEngine();
      final started = Completer<void>();
      final release = Completer<void>();
      engine.onOpen = (source) {
        started.complete();
        return release.future;
      };
      final container = _createContainer(engine);
      final controller = container.read(playbackControllerProvider.notifier);
      final opening = controller.open(Uri.file('/music/track.flac'));
      await started.future;
      final pausing = controller.pause();

      container.dispose();
      release.complete();
      await Future.wait([opening, pausing]);
      await controller.play();

      expect(engine.commands, ['open']);
      expect(engine.hasListeners, isFalse);
      expect(engine.disposeCalls, 1);
    },
  );

  test(
    'late work from a replaced engine cannot alter the new session',
    () async {
      final firstEngine = FakeAudioEngine();
      final secondEngine = FakeAudioEngine();
      final firstStarted = Completer<void>();
      final secondStarted = Completer<void>();
      final firstRelease = Completer<void>();
      final secondRelease = Completer<void>();
      firstEngine.onOpen = (source) {
        firstStarted.complete();
        return firstRelease.future;
      };
      secondEngine.onOpen = (source) {
        secondStarted.complete();
        return secondRelease.future;
      };
      final container = _createContainer(firstEngine);
      final controller = container.read(playbackControllerProvider.notifier);
      final first = controller.open(Uri.file('/music/first.flac'));
      await firstStarted.future;

      container.updateOverrides([
        audioEngineFactoryProvider.overrideWithValue(() => secondEngine),
      ]);
      final replacement = container.read(playbackControllerProvider.notifier);
      final secondSource = Uri.file('/music/second.flac');
      final second = replacement.open(secondSource);
      await secondStarted.future;

      firstRelease.complete();
      await first;
      expect(container.read(playbackControllerProvider).isOpening, isTrue);
      expect(container.read(playbackControllerProvider).source, isNull);

      secondRelease.complete();
      await second;
      expect(container.read(playbackControllerProvider).source, secondSource);
      expect(container.read(playbackControllerProvider).isOpening, isFalse);
      expect(firstEngine.disposeCalls, 1);
    },
  );
}

ProviderContainer _createContainer(FakeAudioEngine engine) {
  return ProviderContainer.test(
    overrides: [audioEngineFactoryProvider.overrideWithValue(() => engine)],
  );
}

Future<PlaybackState> _waitForState(
  ProviderContainer container,
  bool Function(PlaybackState) predicate,
) {
  final completed = Completer<PlaybackState>();
  final subscription = container.listen(playbackControllerProvider, (
    previous,
    next,
  ) {
    if (predicate(next) && !completed.isCompleted) completed.complete(next);
  });
  final current = container.read(playbackControllerProvider);
  if (predicate(current) && !completed.isCompleted) completed.complete(current);
  return completed.future.whenComplete(subscription.close);
}

Future<FlutterErrorDetails> _nextFlutterError() {
  final reported = Completer<FlutterErrorDetails>();
  final previous = FlutterError.onError;
  FlutterError.onError = reported.complete;
  addTearDown(() => FlutterError.onError = previous);
  return reported.future;
}
