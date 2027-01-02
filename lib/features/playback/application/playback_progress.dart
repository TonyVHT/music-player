import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'playback_controller.dart';
import 'playback_session_controller.dart';

final playbackPositionProvider = Provider<int>((ref) {
  final selected = ref.watch(
    playbackProvider.select(
      (s) => (
        track: s.current,
        source: s.currentSource,
        opening: s.isOpening,
        restored: s.restoredPosition,
      ),
    ),
  );
  if (selected.track == null || selected.opening) return 0;
  // Reading the transport would create the audio engine before it is needed.
  if (selected.restored case final restored?) return restored.inSeconds;
  final value = ref.watch(playbackControllerProvider);
  return value.isOpening || value.source != selected.source
      ? 0
      : value.position.inSeconds;
});

final playbackDurationProvider = Provider<int>((ref) {
  final selected = ref.watch(
    playbackProvider.select(
      (s) => (
        track: s.current,
        source: s.currentSource,
        pending: s.isOpening || s.restoredPosition != null,
      ),
    ),
  );
  final track = selected.track;
  if (track == null) return 0;
  if (selected.pending) return track.seconds;
  final value = ref.watch(
    playbackControllerProvider.select(
      (s) => (source: s.source, duration: s.duration),
    ),
  );
  return value.source == selected.source && value.duration > Duration.zero
      ? value.duration.inSeconds
      : track.seconds;
});
