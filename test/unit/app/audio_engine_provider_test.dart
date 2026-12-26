import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/app/audio_engine_provider.dart';
import 'package:musixflow/core/audio/audio_engine.dart';
import 'package:musixflow/core/audio/audio_engine_failure.dart';

void main() {
  test('creates one engine on the first read and reuses it', () {
    final engine = _FakeAudioEngine();
    var creationCalls = 0;
    final container = _createContainer(() {
      creationCalls += 1;
      return engine;
    });

    expect(creationCalls, 0);

    expect(container.read(audioEngineProvider), same(engine));
    expect(container.read(audioEngineProvider), same(engine));

    expect(creationCalls, 1);
  });

  test('does not create or release an unread engine', () {
    final engine = _FakeAudioEngine();
    var creationCalls = 0;
    final container = _createContainer(() {
      creationCalls += 1;
      return engine;
    });

    container.dispose();

    expect(creationCalls, 0);
    expect(engine.disposeCalls, 0);
  });

  test('keeps the session alive after its last listener closes', () async {
    final engine = _FakeAudioEngine();
    final container = _createContainer(() => engine);
    final observedEngines = <AudioEngine>[];
    final subscription = container.listen(
      audioEngineProvider,
      (previous, next) => observedEngines.add(next),
      fireImmediately: true,
    );

    subscription.close();
    await container.pump();

    expect(observedEngines, [engine]);
    expect(engine.disposeCalls, 0);
    expect(container.read(audioEngineProvider), same(engine));
  });

  test('keeps sessions isolated between root containers', () {
    final firstEngine = _FakeAudioEngine();
    final secondEngine = _FakeAudioEngine();
    final firstContainer = _createContainer(() => firstEngine);
    final secondContainer = _createContainer(() => secondEngine);

    expect(firstContainer.read(audioEngineProvider), same(firstEngine));
    expect(secondContainer.read(audioEngineProvider), same(secondEngine));
  });

  test('releases the owned engine once when the container closes', () async {
    final engine = _FakeAudioEngine();
    final container = _createContainer(() => engine);
    container.read(audioEngineProvider);

    container.dispose();
    container.dispose();
    await engine.disposalCompleted.future;

    expect(engine.disposeCalls, 1);
  });

  for (final error in [
    AudioEngineFailure.operationFailed,
    StateError('Unexpected disposal failure'),
  ]) {
    test('reports ${error.runtimeType} from asynchronous disposal', () async {
      final originalStackTrace = StackTrace.current;
      final engine = _FakeAudioEngine(
        disposeAction: () => Future<void>.error(error, originalStackTrace),
      );
      final reportedError = Completer<FlutterErrorDetails>();
      final originalHandler = FlutterError.onError;
      FlutterError.onError = reportedError.complete;
      addTearDown(() => FlutterError.onError = originalHandler);
      final container = _createContainer(() => engine);
      container.read(audioEngineProvider);

      container.dispose();
      final details = await reportedError.future;

      expect(engine.disposeCalls, 1);
      expect(details.exception, same(error));
      expect(details.stack.toString(), originalStackTrace.toString());
      expect(details.library, 'MusicXFlow');
    });
  }
}

ProviderContainer _createContainer(AudioEngine Function() factory) {
  return ProviderContainer.test(
    overrides: [audioEngineFactoryProvider.overrideWithValue(factory)],
  );
}

class _FakeAudioEngine extends Fake implements AudioEngine {
  _FakeAudioEngine({this.disposeAction});

  final Future<void> Function()? disposeAction;
  final disposalCompleted = Completer<void>();
  int disposeCalls = 0;

  @override
  Future<void> dispose() async {
    disposeCalls += 1;
    try {
      final action = disposeAction;
      if (action != null) {
        await action();
      }
    } finally {
      if (!disposalCompleted.isCompleted) {
        disposalCompleted.complete();
      }
    }
  }
}
