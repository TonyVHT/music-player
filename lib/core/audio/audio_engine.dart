import 'audio_engine_failure.dart';

/// Local audio session with broadcast state streams.
///
/// Each subscriber to [playWhenReady], [position], and [duration] receives
/// the current value first, followed by subsequent changes.
abstract interface class AudioEngine {
  /// Playback intent, independent of buffering and seeking.
  Stream<bool> get playWhenReady;

  Stream<Duration> get position;

  /// Unknown duration is [Duration.zero], including while a source loads.
  /// Progress calculations require a positive duration.
  Stream<Duration> get duration;

  /// Transient playback failures. Subscribe before opening a source.
  /// Command failures are thrown by the methods instead.
  Stream<AudioEngineFailure> get failures;

  Future<void> open(Uri source);

  Future<void> play();

  Future<void> pause();

  Future<void> seek(Duration position);

  Future<void> dispose();
}
