import 'dart:async';

import 'package:musixflow/core/audio/audio_engine.dart';
import 'package:musixflow/core/audio/audio_engine_failure.dart';

import 'fake_state.dart';

class FakeAudioEngine implements AudioEngine {
  final intent = FakeState(false);
  final positionState = FakeState(Duration.zero);
  final durationState = FakeState(Duration.zero);
  final _failures = StreamController<AudioEngineFailure>.broadcast();

  final commands = <String>[];
  final openedSources = <Uri>[];
  final soughtPositions = <Duration>[];
  int disposeCalls = 0;
  Future<void>? _disposal;

  Future<void> Function(Uri source)? onOpen;
  Future<void> Function()? onPlay;
  Future<void> Function()? onPause;
  Future<void> Function(Duration position)? onSeek;

  @override
  Stream<bool> get playWhenReady => intent.stream;

  @override
  Stream<Duration> get position => positionState.stream;

  @override
  Stream<Duration> get duration => durationState.stream;

  @override
  Stream<AudioEngineFailure> get failures => _failures.stream;

  bool get hasAllListeners =>
      intent.hasListener &&
      positionState.hasListener &&
      durationState.hasListener &&
      _failures.hasListener;

  bool get hasListeners =>
      intent.hasListener ||
      positionState.hasListener ||
      durationState.hasListener ||
      _failures.hasListener;

  void emitFailure(AudioEngineFailure failure) => _failures.add(failure);

  @override
  Future<void> open(Uri source) async {
    commands.add('open');
    openedSources.add(source);
    await onOpen?.call(source);
  }

  @override
  Future<void> play() async {
    commands.add('play');
    await onPlay?.call();
  }

  @override
  Future<void> pause() async {
    commands.add('pause');
    await onPause?.call();
  }

  @override
  Future<void> seek(Duration position) async {
    commands.add('seek');
    soughtPositions.add(position);
    await onSeek?.call(position);
  }

  @override
  Future<void> dispose() => _disposal ??= _dispose();

  Future<void> _dispose() async {
    disposeCalls += 1;
    await Future.wait<void>([
      intent.close(),
      positionState.close(),
      durationState.close(),
      _failures.close(),
    ]);
  }
}
