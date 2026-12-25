import 'audio_engine_failure.dart';

abstract interface class AudioEngine {
  /// Transient playback failures. Subscribe before opening a source.
  /// Command failures are thrown by the methods instead.
  Stream<AudioEngineFailure> get failures;

  Future<void> open(Uri source);

  Future<void> play();

  Future<void> pause();

  Future<void> seek(Duration position);

  Future<void> dispose();
}
