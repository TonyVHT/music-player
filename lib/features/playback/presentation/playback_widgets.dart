import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/navigation.dart';
import '../../../app/storage_availability_provider.dart';
import '../../../app/theme.dart';
import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/cover_art.dart';
import '../../../shared/widgets/playback_gestures.dart';
import '../application/playback_progress.dart';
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
    this.collection,
    this.onMore,
    this.onTap,
    this.trailing,
  }) : assert(collection != null || onTap != null);
  final Track track;

  /// Queue started by the default tap action; unused when [onTap] is set.
  final List<Track>? collection;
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
          ? _TrackCover(track: track, active: active)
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
            ? TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
              )
            : null,
      ),
      subtitle: Text(
        available
            ? '${context.l10n.artistLabel(track.artist)} · '
                  '${formatTime(track.seconds)}'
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
                  icon: const Icon(Icons.more_horiz_rounded),
                )),
      onLongPress: onMore,
      onTap: onTap ?? () => playTrack(context, ref, collection!, track),
    );
  }
}

class UnavailableTrackTile extends StatelessWidget {
  const UnavailableTrackTile({
    super.key,
    required this.removeLabel,
    required this.onRemove,
  });
  final String removeLabel;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.music_off_outlined),
    title: Text(context.l10n.libraryUnavailable),
    trailing: IconButton(
      tooltip: removeLabel,
      onPressed: onRemove,
      icon: const Icon(Icons.remove_circle_outline_rounded),
    ),
  );
}

class _TrackCover extends StatelessWidget {
  const _TrackCover({required this.track, required this.active});
  final Track track;
  final bool active;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      CoverArt(track: track, size: 48),
      if (active)
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: .6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.graphic_eq_rounded,
            color: Colors.white,
            semanticLabel: context.l10n.nowPlaying,
          ),
        ),
    ],
  );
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
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Material(
          color: colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(surfaceRadius),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _MiniProgress(),
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      dense: false,
                      contentPadding: const EdgeInsets.only(
                        left: 12,
                        right: 16,
                      ),
                      leading: CoverArt(track: track, size: 40),
                      title: Text(
                        track.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        context.l10n.artistLabel(track.artist),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => openPlayer(context, ref),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('mini-play'),
                    tooltip: state.isPlayIntended
                        ? context.l10n.pause
                        : context.l10n.play,
                    onPressed: state.failure == null
                        ? ref.read(playbackProvider.notifier).togglePlay
                        : null,
                    icon: Icon(
                      state.isPlayIntended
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
      ),
    );
  }
}

/// Bottom surface shared by the main navigation and secondary screens.
class BottomDock extends StatelessWidget {
  const BottomDock({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}

/// Mini-player for screens without main navigation; no dock when idle.
class MiniPlayerDock extends ConsumerWidget {
  const MiniPlayerDock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(playbackProvider.select((s) => s.current == null))
      ? const SafeArea(top: false, child: SizedBox.shrink())
      : const BottomDock(child: MiniPlayer());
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
