import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart' as mpv;
import 'package:musixflow/core/audio/audio_engine_failure.dart';
import 'package:musixflow/core/audio/mpv_audio_engine.dart';

void main() {
  group('local sources', () {
    final sources = [
      Uri.file('/music/Example track.flac'),
      Uri.parse('content://media/external/audio/media/1'),
    ];

    for (final source in sources) {
      test('opens a ${source.scheme} source without playing', () async {
        final player = _createPlayer();
        final engine = MpvAudioEngine(player);

        await engine.open(source);

        expect(player.openedMedia?.uri, source.toString());
        expect(player.playOnOpen, isFalse);
      });
    }

    for (final source in [
      'https://example.com/track.flac',
      'http://example.com/track.flac',
      'asset:///audio/track.flac',
      '/music/track.flac',
    ]) {
      test('rejects $source before calling the player', () async {
        final player = _createPlayer();
        final engine = MpvAudioEngine(player);

        await expectLater(
          engine.open(Uri.parse(source)),
          throwsA(AudioEngineFailure.unsupportedSource),
        );

        expect(player.openedMedia, isNull);
      });
    }
  });

  group('command failures', () {
    const cases = <({mpv.PlayerException error, AudioEngineFailure failure})>[
      (
        error: mpv.PlayerInitException('Initialization failed'),
        failure: AudioEngineFailure.initializationFailed,
      ),
      (
        error: mpv.SourceException('file:///music/missing.flac', 'Not found'),
        failure: AudioEngineFailure.sourceUnavailable,
      ),
      (
        error: mpv.PlayerDisposedException(),
        failure: AudioEngineFailure.disposed,
      ),
      (
        error: mpv.MpvCommandException(
          name: 'loadfile',
          code: mpv.MpvError.mpvErrorCommand,
          message: 'Command failed',
        ),
        failure: AudioEngineFailure.operationFailed,
      ),
      (
        error: mpv.MediaSessionException(
          mpv.MediaSessionRefusal.otherPlayer,
          'Another player owns the session',
        ),
        failure: AudioEngineFailure.operationFailed,
      ),
    ];

    for (final scenario in cases) {
      test('converts ${scenario.error.runtimeType}', () async {
        final player = _createPlayer()..commandFailure = scenario.error;
        final engine = MpvAudioEngine(player);

        await expectLater(
          engine.open(Uri.file('/music/track.flac')),
          throwsA(scenario.failure),
        );
      });
    }

    test(
      'preserves the original stack trace when converting a failure',
      () async {
        final originalStackTrace = StackTrace.current;
        final player = _createPlayer()
          ..commandFailure = const mpv.PlayerInitException(
            'Initialization failed',
          )
          ..commandStackTrace = originalStackTrace;
        final engine = MpvAudioEngine(player);

        try {
          await engine.open(Uri.file('/music/track.flac'));
          fail('Expected an initialization failure');
        } on AudioEngineFailure catch (failure, stackTrace) {
          expect(failure, AudioEngineFailure.initializationFailed);
          expect(stackTrace.toString(), originalStackTrace.toString());
        }
      },
    );

    test('propagates programming errors without converting them', () async {
      final error = StateError('Invalid player state');
      final player = _createPlayer()..commandFailure = error;
      final engine = MpvAudioEngine(player);

      await expectLater(
        engine.seek(const Duration(seconds: 10)),
        throwsA(same(error)),
      );
    });
  });

  group('playback failures', () {
    const cases = <({int code, AudioEngineFailure failure})>[
      (
        code: mpv.MpvError.mpvErrorUnknownFormat,
        failure: AudioEngineFailure.unsupportedFormat,
      ),
      (
        code: mpv.MpvError.mpvErrorNothingToPlay,
        failure: AudioEngineFailure.unsupportedFormat,
      ),
      (
        code: mpv.MpvError.mpvErrorLoadingFailed,
        failure: AudioEngineFailure.sourceUnavailable,
      ),
      (
        code: mpv.MpvError.mpvErrorAoInitFailed,
        failure: AudioEngineFailure.initializationFailed,
      ),
      (
        code: mpv.MpvError.mpvErrorGeneric,
        failure: AudioEngineFailure.operationFailed,
      ),
    ];

    for (final scenario in cases) {
      test('reports mpv error ${scenario.code} after open succeeds', () async {
        final player = _createPlayer();
        final engine = MpvAudioEngine(player);
        final receivedFailure = expectLater(
          engine.failures,
          emits(scenario.failure),
        );

        await engine.open(Uri.file('/music/track.flac'));
        player.emitFailure(
          mpv.EndFileError(
            reason: mpv.MpvEndFileReason.error,
            code: scenario.code,
            message: 'Playback failed',
          ),
        );

        await receivedFailure;
      });
    }

    test('reports a source failure when recovery gives up', () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);
      final receivedFailure = expectLater(
        engine.failures,
        emits(AudioEngineFailure.sourceUnavailable),
      );

      player.emitFailure(
        const mpv.NetworkError(
          cause: mpv.NetworkCause.network,
          attempt: 1,
          givenUp: true,
        ),
      );

      await receivedFailure;
    });

    test('ignores diagnostic logs and ongoing recovery events', () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);
      final receivedFailures = expectLater(
        engine.failures,
        emitsInOrder([AudioEngineFailure.operationFailed, emitsDone]),
      );

      player.emitFailure(
        const mpv.LogError(
          prefix: 'decoder',
          level: mpv.LogLevel.error,
          text: 'A recoverable diagnostic',
        ),
      );
      player.emitFailure(
        const mpv.NetworkError(cause: mpv.NetworkCause.network, attempt: 1),
      );
      player.emitFailure(
        const mpv.EndFileError(
          reason: mpv.MpvEndFileReason.error,
          code: mpv.MpvError.mpvErrorGeneric,
          message: 'Playback failed',
        ),
      );
      await engine.dispose();

      await receivedFailures;
    });

    test('delivers failures to multiple subscribers', () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);
      final firstSubscriber = expectLater(
        engine.failures,
        emits(AudioEngineFailure.sourceUnavailable),
      );
      final secondSubscriber = expectLater(
        engine.failures,
        emits(AudioEngineFailure.sourceUnavailable),
      );

      player.emitFailure(
        const mpv.EndFileError(
          reason: mpv.MpvEndFileReason.error,
          code: mpv.MpvError.mpvErrorLoadingFailed,
          message: 'File unavailable',
        ),
      );

      await Future.wait([firstSubscriber, secondSubscriber]);
    });

    test('canceling a subscriber detaches it from the player', () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);
      final receivedFailures = <AudioEngineFailure>[];
      final subscription = engine.failures.listen(receivedFailures.add);
      addTearDown(subscription.cancel);

      expect(player.hasErrorListener, isTrue);

      await subscription.cancel();

      expect(player.hasErrorListener, isFalse);
    });
  });

  test('play and pause preserve the selected playback position', () async {
    final player = _createPlayer();
    final engine = MpvAudioEngine(player);
    const position = Duration(seconds: 15);

    await engine.open(Uri.file('/music/track.flac'));
    await engine.seek(position);
    await engine.play();

    expect(player.isPlaying, isTrue);
    expect(player.position, position);

    await engine.pause();

    expect(player.isPlaying, isFalse);
    expect(player.position, position);
  });

  test(
    'dispose releases the player and completes the failure stream',
    () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);
      final streamCompleted = expectLater(engine.failures, emitsDone);

      await engine.dispose();
      await streamCompleted;

      expect(player.isDisposed, isTrue);
      expect(player.disposeCalls, 1);
      expect(player.hasErrorListener, isFalse);

      await expectLater(engine.play(), throwsA(AudioEngineFailure.disposed));
    },
  );
}

_FakePlayer _createPlayer() {
  final player = _FakePlayer();
  addTearDown(player.closeErrors);
  return player;
}

class _FakePlayer extends Fake implements mpv.PlayerApi {
  final _errors = StreamController<mpv.PlayerError>.broadcast();

  Object? commandFailure;
  StackTrace? commandStackTrace;
  mpv.Media? openedMedia;
  bool? playOnOpen;
  bool isPlaying = false;
  bool isDisposed = false;
  int disposeCalls = 0;
  Duration position = Duration.zero;

  @override
  mpv.PlayerStream get stream => _FakePlayerStream(_errors.stream);

  bool get hasErrorListener => _errors.hasListener;

  void emitFailure(mpv.PlayerError error) => _errors.add(error);

  Future<void> closeErrors() => _errors.close();

  @override
  Future<void> open(mpv.Media media, {bool? play}) async {
    _checkFailure();
    openedMedia = media;
    playOnOpen = play;
    isPlaying = play ?? false;
    position = Duration.zero;
  }

  @override
  Future<void> play() async {
    _checkFailure();
    isPlaying = true;
  }

  @override
  Future<void> pause() async {
    _checkFailure();
    isPlaying = false;
  }

  @override
  Future<void> seek(
    Duration position, {
    bool relative = false,
    bool exact = false,
  }) async {
    _checkFailure();
    this.position = relative ? this.position + position : position;
  }

  @override
  Future<void> dispose() async {
    disposeCalls += 1;
    isDisposed = true;
    isPlaying = false;
    await closeErrors();
  }

  void _checkFailure() {
    if (isDisposed) {
      throw const mpv.PlayerDisposedException();
    }

    final failure = commandFailure;
    if (failure != null) {
      Error.throwWithStackTrace(
        failure,
        commandStackTrace ?? StackTrace.current,
      );
    }
  }
}

class _FakePlayerStream extends Fake implements mpv.PlayerStream {
  _FakePlayerStream(this.error);

  @override
  final Stream<mpv.PlayerError> error;
}
