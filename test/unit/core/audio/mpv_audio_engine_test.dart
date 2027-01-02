import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart' as mpv;
import 'package:musixflow/core/audio/audio_engine_failure.dart';
import 'package:musixflow/core/audio/mpv_audio_engine.dart';
import 'package:musixflow/core/audio/system_controls.dart';
import 'package:musixflow/features/equalizer/domain/equalizer_state.dart';

import '../../../support/fake_state.dart';
import '../../../support/file_references.dart';

void main() {
  for (final level in [mpv.LogLevel.error, mpv.LogLevel.fatal]) {
    test(
      'reports unavailable audio output for SDK ${level.name} events',
      () async {
        final player = _createPlayer();
        final engine = MpvAudioEngine(player);
        final received = expectLater(
          engine.failures,
          emitsInOrder([AudioEngineFailure.outputUnavailable, emitsDone]),
        );

        player.emitFailure(
          mpv.LogError(
            prefix: 'mpv_audio_kit',
            level: level,
            text: 'Audio output is unavailable',
          ),
        );
        await player.closeStreams();

        await received;
      },
    );
  }

  group('equalizer', () {
    const settings = (preamp: -6.0, bands: standardBands);

    test('a source opens with the last settings and 24-bit output', () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);
      unawaited(engine.setEqualizer(settings));
      await engine.open(Uri.parse('file:///song.flac'));

      expect(player.outputFormat, mpv.Format.float32);
      final preamp = player.appliedEffects.last[1] as mpv.HighshelfEffect;
      expect(preamp.gain, -6);
    });

    test('a second change also waits for new filters to work', () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);
      await engine.open(Uri.parse('file:///song.flac'));
      unawaited(engine.setEqualizer(settings));
      final second = engine.setEqualizer((preamp: -3, bands: standardBands));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(player.appliedEffects, hasLength(1));

      await second;
      final preamp = player.appliedEffects.last[1] as mpv.HighshelfEffect;
      expect(preamp.gain, -3);
    });

    test('filters that failed once do not block later changes', () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);
      await engine.open(Uri.parse('file:///song.flac'));
      player.commandFailure = const mpv.MpvCommandException(
        name: 'af',
        code: -12,
        message: 'refused',
      );
      await expectLater(
        engine.setEqualizer(settings),
        throwsA(AudioEngineFailure.operationFailed),
      );

      player.commandFailure = null;
      await engine.open(Uri.parse('file:///other.flac'));
      await engine.setEqualizer((preamp: -3, bands: standardBands));
      final preamp = player.appliedEffects.last[1] as mpv.HighshelfEffect;
      expect(preamp.gain, -3);
    });

    test('the filters leave with the next source once it is off', () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);
      await engine.open(Uri.parse('file:///song.flac'));
      expect(player.appliedEffects, isEmpty);
      unawaited(engine.setEqualizer(settings));
      await engine.open(Uri.parse('file:///song.flac'));
      await engine.setEqualizer(null);
      expect(player.appliedEffects.last, isNotEmpty);
      await engine.open(Uri.parse('file:///other.flac'));
      expect(player.appliedEffects.last, isEmpty);
    });

    test('the rate skips unknown values and repetitions', () async {
      final player = _createPlayer();
      final received = expectLater(
        MpvAudioEngine(player).equalizerRate,
        emitsInOrder([44100, 192000, emitsDone]),
      );
      for (final rate in [null, 22050, null, 44100, 192000]) {
        player.emitAudioParams(mpv.AudioParams(sampleRate: rate));
      }
      await player.closeStreams();
      await received;
    });

    test('the last rate is available without earlier subscribers', () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);

      player.emitAudioParams(const mpv.AudioParams(sampleRate: 96000));
      player.emitAudioParams(const mpv.AudioParams());
      await player.closeStreams();

      expect(await engine.equalizerRate.first, 96000);
      expect(await engine.equalizerRate.first, 96000);
    });

    test(
      'new subscribers receive the retained rate and later changes',
      () async {
        final player = _createPlayer();
        final engine = MpvAudioEngine(player);
        final firstRate = engine.equalizerRate.first;
        player.emitAudioParams(const mpv.AudioParams(sampleRate: 11025));
        expect(await firstRate, 44100);

        final rates = engine.equalizerRate;
        expect(rates.isBroadcast, isTrue);
        final first = expectLater(
          rates,
          emitsInOrder([44100, 192000, emitsDone]),
        );
        final second = expectLater(
          rates,
          emitsInOrder([44100, 192000, emitsDone]),
        );
        player.emitAudioParams(const mpv.AudioParams());
        player.emitAudioParams(const mpv.AudioParams(sampleRate: 192000));
        await player.closeStreams();

        await Future.wait([first, second]);
      },
    );

    test('rate stream errors do not prevent later rate updates', () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);
      final error = StateError('Audio parameters unavailable');
      final received = expectLater(
        engine.equalizerRate,
        emitsInOrder([emitsError(same(error)), 44100, emitsDone]),
      );

      player.emitAudioParamsError(error);
      player.emitAudioParams(const mpv.AudioParams(sampleRate: 44100));
      await player.closeStreams();

      await received;
    });

    test('a newer change replaces one in progress', () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);
      final first = engine.setEqualizer(settings);
      await engine.setEqualizer((preamp: -3, bands: standardBands));
      await first;
      final preamp = player.appliedEffects.last[1] as mpv.HighshelfEffect;
      expect(preamp.gain, -3);
    });

    test('a refused change is reported and can be repeated', () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);
      player.commandFailure = const mpv.MpvCommandException(
        name: 'af',
        code: -12,
        message: 'refused',
      );
      await expectLater(
        engine.setEqualizer(settings),
        throwsA(AudioEngineFailure.operationFailed),
      );
      player.commandFailure = null;
      await engine.setEqualizer(settings);
      expect(player.appliedEffects, isNotEmpty);
    });
  });

  group('playback state streams', () {
    test(
      'emits one completion for each transition to a completed track',
      () async {
        final player = _createPlayer();
        final engine = MpvAudioEngine(player);
        final received = expectLater(
          engine.completed,
          emitsInOrder([null, null, emitsDone]),
        );

        player.emitCompleted(false);
        player.emitCompleted(true);
        player.emitCompleted(true);
        player.emitCompleted(false);
        player.emitCompleted(true);
        await player.closeStreams();
        await received;
      },
    );

    test('forwards current playback intent and subsequent changes', () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);
      final receivedValues = expectLater(
        engine.playWhenReady,
        emitsInOrder([false, true, false, emitsDone]),
      );

      player.isPlaying = true;
      player.isPlaying = false;
      await player.closeStreams();

      await receivedValues;
    });

    test('forwards position changes independently of duration', () async {
      final player = _createPlayer()
        ..position = const Duration(seconds: 3)
        ..duration = const Duration(minutes: 4);
      final engine = MpvAudioEngine(player);
      final receivedValues = expectLater(
        engine.position,
        emitsInOrder([
          const Duration(seconds: 3),
          const Duration(seconds: 15),
          const Duration(seconds: 9),
          emitsDone,
        ]),
      );

      player.position = const Duration(seconds: 15);
      player.position = const Duration(seconds: 9);
      await player.closeStreams();

      await receivedValues;
    });

    test('preserves unknown duration and later duration changes', () async {
      final player = _createPlayer()..position = const Duration(seconds: 12);
      final engine = MpvAudioEngine(player);
      final receivedValues = expectLater(
        engine.duration,
        emitsInOrder([
          Duration.zero,
          const Duration(minutes: 3),
          Duration.zero,
          const Duration(minutes: 4),
          emitsDone,
        ]),
      );

      player.duration = const Duration(minutes: 3);
      player.duration = Duration.zero;
      player.duration = const Duration(minutes: 4);
      await player.closeStreams();

      await receivedValues;
    });

    test('gives each new subscriber the latest state', () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);
      final intent = engine.playWhenReady;
      final positions = engine.position;
      final durations = engine.duration;

      player.isPlaying = true;
      player.position = const Duration(seconds: 15);
      player.duration = const Duration(minutes: 4);

      await expectLater(intent, emits(true));
      await expectLater(positions, emits(const Duration(seconds: 15)));
      await expectLater(durations, emits(const Duration(minutes: 4)));

      player.isPlaying = false;
      player.position = const Duration(seconds: 30);
      player.duration = const Duration(minutes: 5);

      await expectLater(intent, emits(false));
      await expectLater(positions, emits(const Duration(seconds: 30)));
      await expectLater(durations, emits(const Duration(minutes: 5)));
    });

    test('supports independent subscribers to a state stream', () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);
      final positions = engine.position;
      final firstSubscriber = expectLater(
        positions,
        emitsInOrder([Duration.zero, const Duration(seconds: 15)]),
      );
      final secondSubscriber = expectLater(
        positions,
        emitsInOrder([
          Duration.zero,
          const Duration(seconds: 15),
          const Duration(seconds: 30),
          emitsDone,
        ]),
      );

      expect(engine.playWhenReady.isBroadcast, isTrue);
      expect(positions.isBroadcast, isTrue);
      expect(engine.duration.isBroadcast, isTrue);

      player.position = const Duration(seconds: 15);
      await firstSubscriber;
      player.position = const Duration(seconds: 30);
      await player.closeStreams();

      await secondSubscriber;
    });
  });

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
        failure: AudioEngineFailure.outputUnavailable,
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
        const mpv.LogError(
          prefix: 'mpv_audio_kit',
          level: mpv.LogLevel.warn,
          text: 'A diagnostic warning',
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

  group('system controls', () {
    test('forward the commands that the queue handles', () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);
      final received = expectLater(
        engine.systemCommands,
        emitsInOrder([...SystemCommand.values, emitsDone]),
      );

      for (final command in const [
        mpv.MediaSessionCommand.play,
        mpv.MediaSessionCommand.pause,
        mpv.MediaSessionCommand.seekTo(Duration(seconds: 4)),
        mpv.MediaSessionCommand.playPause,
        mpv.MediaSessionCommand.next,
        mpv.MediaSessionCommand.previous,
      ]) {
        player.emitCommand(command);
      }
      await player.closeStreams();
      await received;
    });

    test('show the track and offer Next only when there is one', () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);
      final artwork = Uint8List.fromList([1, 2, 3]);

      await engine.showNowPlaying(
        NowPlaying(
          title: 'Title',
          artist: '',
          album: 'Album',
          hasNext: true,
          artwork: artwork,
        ),
      );
      final session = player.mediaSession!;
      expect(
        (session.title, session.artist, session.album),
        ('Title', '', 'Album'),
      );
      expect(
        session.artwork,
        isA<mpv.MediaSessionArtworkCustom>().having(
          (artwork) => artwork.cover.bytes,
          'bytes',
          artwork,
        ),
      );
      expect(session.actions, contains(mpv.MediaAction.next));
      expect(session.autoApplyPlaylistNavigation, isFalse);
      expect(session.interruptionPolicy, mpv.InterruptionPolicy.pauseAndResume);

      await engine.showNowPlaying(
        const NowPlaying(title: 'Last', artist: '', album: '', hasNext: false),
      );
      expect(
        player.mediaSession!.actions,
        isNot(contains(mpv.MediaAction.next)),
      );
      expect(player.mediaSession!.artwork, mpv.MediaSessionArtwork.embedded);

      await engine.showNowPlaying(null);
      expect(player.mediaSession, isNull);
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
    'dispose releases the player while a rate subscriber is paused',
    () async {
      final player = _createPlayer();
      final engine = MpvAudioEngine(player);
      final streamCompleted = Completer<void>();
      final subscription = engine.equalizerRate.listen(
        (_) {},
        onDone: streamCompleted.complete,
      );
      subscription.pause();

      final disposal = engine.dispose();
      try {
        await disposal.timeout(const Duration(seconds: 5));
        expect(player.isDisposed, isTrue);
        expect(player.disposeCalls, 1);
        expect(player.hasAudioParamsListener, isFalse);
        expect(streamCompleted.isCompleted, isFalse);

        subscription.resume();
        await streamCompleted.future;
      } finally {
        await subscription.cancel();
        await disposal;
      }
    },
  );

  test('dispose releases the player and completes all streams', () async {
    final player = _createPlayer();
    final engine = MpvAudioEngine(player);
    final streamsCompleted = Future.wait([
      expectLater(engine.failures, emitsDone),
      expectLater(engine.playWhenReady, emitsInOrder([false, emitsDone])),
      expectLater(engine.position, emitsInOrder([Duration.zero, emitsDone])),
      expectLater(engine.duration, emitsInOrder([Duration.zero, emitsDone])),
      expectLater(engine.completed, emitsDone),
      expectLater(engine.equalizerRate, emitsDone),
    ]);

    await engine.dispose();
    await streamsCompleted;

    expect(player.isDisposed, isTrue);
    expect(player.disposeCalls, 1);
    expect(player.hasErrorListener, isFalse);
    expect(player.hasAudioParamsListener, isFalse);

    await expectLater(engine.play(), throwsA(AudioEngineFailure.disposed));
  });

  test('the bundled engine opens nothing that a file refers to', () async {
    mpv.MpvAudioKit.ensureInitialized();
    final player = mpv.Player();
    await player.setAudioDriver('null');
    final engine = MpvAudioEngine(player);
    addTearDown(engine.dispose);
    final references = await FileReferences.start();

    for (final file in references.files) {
      final failure = engine.failures.first;
      await engine.open(file);
      await engine.play();
      expect(await failure, AudioEngineFailure.unsupportedFormat);
    }
    expect(references.requestCount, 0);

    final duration = engine.duration.firstWhere((d) => d > Duration.zero);
    await engine.open(File('test/fixtures/audio/mp3.mp3').absolute.uri);
    expect(await duration, isNotNull);
  });
}

_FakePlayer _createPlayer() {
  final player = _FakePlayer();
  addTearDown(player.closeStreams);
  return player;
}

class _FakePlayer extends Fake implements mpv.PlayerApi {
  final _errors = StreamController<mpv.PlayerError>.broadcast();
  final _completed = StreamController<bool>.broadcast();
  final _playWhenReady = FakeState(false);
  final _position = FakeState(Duration.zero);
  final _duration = FakeState(Duration.zero);

  final _audioParams = StreamController<mpv.AudioParams>.broadcast();
  void emitAudioParams(mpv.AudioParams params) => _audioParams.add(params);
  void emitAudioParamsError(Object error) => _audioParams.addError(error);
  bool get hasAudioParamsListener => _audioParams.hasListener;

  final _commands = StreamController<mpv.MediaSessionCommand>.broadcast();
  void emitCommand(mpv.MediaSessionCommand command) => _commands.add(command);

  mpv.MediaSession? mediaSession;
  @override
  Future<void> setMediaSession(mpv.MediaSession? session) async {
    _checkFailure();
    mediaSession = session;
  }

  Object? commandFailure;
  StackTrace? commandStackTrace;
  mpv.Media? openedMedia;
  mpv.Format? outputFormat;
  final appliedEffects = <List<mpv.AudioEffect>>[];
  bool? playOnOpen;
  bool isDisposed = false;
  int disposeCalls = 0;

  bool get isPlaying => _playWhenReady.value;
  set isPlaying(bool value) => _playWhenReady.update(value);

  Duration get position => _position.value;
  set position(Duration value) => _position.update(value);

  Duration get duration => _duration.value;
  set duration(Duration value) => _duration.update(value);

  @override
  mpv.PlayerStream get stream => _FakePlayerStream(
    error: _errors.stream,
    playWhenReady: _playWhenReady.stream,
    position: _position.stream,
    duration: _duration.stream,
    completed: _completed.stream,
    mediaSessionCommands: _commands.stream,
    audioParams: _audioParams.stream,
  );

  bool get hasErrorListener => _errors.hasListener;

  void emitFailure(mpv.PlayerError error) => _errors.add(error);
  void emitCompleted(bool completed) => _completed.add(completed);

  Future<void> closeStreams() async {
    await Future.wait<void>([
      _errors.close(),
      _completed.close(),
      _commands.close(),
      _audioParams.close(),
      _playWhenReady.close(),
      _position.close(),
      _duration.close(),
    ]);
  }

  @override
  Future<void> setRawProperty(String name, String value) async =>
      _checkFailure();

  @override
  Future<void> setAudioFormat(mpv.Format format) async {
    _checkFailure();
    outputFormat = format;
  }

  @override
  Future<void> setAudioEffects(List<mpv.AudioEffect> effects) async {
    _checkFailure();
    appliedEffects.add(effects);
  }

  @override
  Future<void> open(mpv.Media media, {bool? play}) async {
    _checkFailure();
    openedMedia = media;
    playOnOpen = play;
    isPlaying = play ?? false;
    position = Duration.zero;
    duration = Duration.zero;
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
    await closeStreams();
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
  _FakePlayerStream({
    required this.error,
    required this.playWhenReady,
    required this.position,
    required this.duration,
    required this.completed,
    required this.mediaSessionCommands,
    required this.audioParams,
  });

  @override
  final Stream<mpv.PlayerError> error;

  @override
  final Stream<bool> playWhenReady;

  @override
  final Stream<Duration> position;

  @override
  final Stream<Duration> duration;

  @override
  final Stream<bool> completed;

  @override
  final Stream<mpv.MediaSessionCommand> mediaSessionCommands;

  @override
  final Stream<mpv.AudioParams> audioParams;
}
