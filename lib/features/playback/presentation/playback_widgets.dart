import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/navigation.dart';
import '../../../app/storage_availability_provider.dart';
import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/playback_gestures.dart';
import '../application/playback_session_controller.dart';

void playTrack(
  BuildContext context,
  WidgetRef ref,
  List<Track> collection,
  Track track, {
  int? selectedIndex,
}) {
  final opened = ref
      .read(playbackProvider.notifier)
      .open(collection, track, selectedIndex: selectedIndex);
  if (!opened) {
    notice(context, context.l10n.libraryUnavailable);
  } else {
    openPlayer(context, ref);
  }
}

class TrackTile extends ConsumerWidget {
  const TrackTile({
    super.key,
    required this.track,
    required this.collection,
    this.onMore,
    this.onTap,
    this.trailing,
  });
  final Track track;
  final List<Track> collection;
  final VoidCallback? onMore, onTap;
  final Widget? trailing;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final available = ref.watch(
      storageAvailabilityProvider.select(
        (storage) => storage.isAvailable(track),
      ),
    );
    final active = ref.watch(
      playbackProvider.select((s) => s.current?.id == track.id),
    );
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
      leading: available
          ? CoverArt(art: track.art, size: 48)
          : Icon(
              Icons.music_off_outlined,
              size: 48,
              semanticLabel: context.l10n.libraryUnavailable,
            ),
      title: Text(
        track.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: active
            ? TextStyle(color: Theme.of(context).colorScheme.primary)
            : null,
      ),
      subtitle: Text(
        available
            ? '${track.artist} · ${formatTime(track.seconds)}'
            : context.l10n.libraryUnavailable,
        maxLines: 2,
      ),
      trailing:
          trailing ??
          (onMore == null
              ? null
              : IconButton(
                  tooltip: context.l10n.more,
                  onPressed: onMore,
                  icon: const Icon(Icons.more_horiz),
                )),
      onLongPress: onMore,
      onTap: onTap ?? () => playTrack(context, ref, collection, track),
    );
  }
}

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playbackProvider);
    final track = state.current;
    if (track == null) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return PlaybackGestures(
      key: const ValueKey('mini-gestures'),
      label: track.title,
      hint: context.l10n.miniGestureHint,
      translateChild: false,
      onNext: state.hasNext
          ? () => ref.read(playbackProvider.notifier).skip(1)
          : null,
      onPrevious: state.hasPrevious
          ? () => ref
                .read(playbackProvider.notifier)
                .skip(-1, restartCurrent: false)
          : null,
      onUp: () => openPlayer(context, ref),
      child: Material(
        color: colors.surfaceContainerHigh,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _MiniProgress(),
            Row(
              children: [
                const SizedBox(width: 12),
                CoverArt(art: track.art, size: 40),
                Expanded(
                  child: ListTile(
                    dense: false,
                    title: Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      track.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => openPlayer(context, ref),
                  ),
                ),
                IconButton(
                  key: const ValueKey('mini-play'),
                  tooltip: state.playing
                      ? context.l10n.pause
                      : context.l10n.play,
                  onPressed: state.failure == null && !state.isOpening
                      ? ref.read(playbackProvider.notifier).togglePlay
                      : null,
                  icon: Icon(
                    state.playing
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniProgress extends ConsumerWidget {
  const _MiniProgress();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seconds = ref.watch(playbackDurationProvider);
    final position = ref.watch(playbackPositionProvider);
    return LinearProgressIndicator(
      value: seconds > 0 ? (position / seconds).clamp(0.0, 1.0) : null,
      minHeight: 2,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
    );
  }
}
