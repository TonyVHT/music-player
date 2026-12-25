import '../../../core/audio/audio_engine_failure.dart';

final class PlaybackState {
  const PlaybackState({
    this.source,
    this.isOpening = false,
    this.playWhenReady = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.failure,
  });

  /// The last source accepted by an open command; decoding can still fail.
  final Uri? source;
  final bool isOpening;
  final bool playWhenReady;
  final Duration position;
  final Duration duration;
  final AudioEngineFailure? failure;

  /// Indeterminate while opening or while the duration is unknown.
  double? get progress {
    if (isOpening || duration <= Duration.zero) return null;

    return (position.inMicroseconds / duration.inMicroseconds)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  /// Omit nullable-field callbacks to preserve values; return null to clear.
  PlaybackState copyWith({
    Uri? Function()? source,
    bool? isOpening,
    bool? playWhenReady,
    Duration? position,
    Duration? duration,
    AudioEngineFailure? Function()? failure,
  }) {
    return PlaybackState(
      source: source == null ? this.source : source(),
      isOpening: isOpening ?? this.isOpening,
      playWhenReady: playWhenReady ?? this.playWhenReady,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      failure: failure == null ? this.failure : failure(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlaybackState &&
          source == other.source &&
          isOpening == other.isOpening &&
          playWhenReady == other.playWhenReady &&
          position == other.position &&
          duration == other.duration &&
          failure == other.failure;

  @override
  int get hashCode => Object.hash(
    source,
    isOpening,
    playWhenReady,
    position,
    duration,
    failure,
  );
}
