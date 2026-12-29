import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'playback_controller.dart';
import 'playback_session_controller.dart';

final playbackPositionProvider = Provider<int>((ref) {
  final selected = ref.watch(
    playbackProvider.select((s) => (track: s.current, opening: s.isOpening)),
  );
  if (selected.track == null || selected.opening) return 0;
  final value = ref.watch(playbackControllerProvider);
  return value.isOpening || value.source != selected.track!.source
      ? 0
      : value.position.inSeconds;
});

final playbackDurationProvider = Provider<int>((ref) {
  final selected = ref.watch(
    playbackProvider.select((s) => (track: s.current, opening: s.isOpening)),
  );
  final track = selected.track;
  if (track == null) return 0;
  if (selected.opening) return track.seconds;
  final value = ref.watch(playbackControllerProvider);
  return value.source == track.source && value.duration > Duration.zero
      ? value.duration.inSeconds
      : track.seconds;
});
