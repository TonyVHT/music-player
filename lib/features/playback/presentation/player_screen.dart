import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_page.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/cover_art.dart';
import '../../equalizer/presentation/equalizer_screen.dart';
import '../application/playback_session_controller.dart';
import 'player_details.dart';
import 'player_progress.dart';
import 'player_surface.dart';
import 'player_transport.dart';
import 'queue_screen.dart';
import 'track_actions.dart';
import 'track_strip.dart';

void _minimize(BuildContext context) {
  final navigator = Navigator.of(context);
  if (navigator.canPop()) navigator.pop();
}

class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(
      playbackProvider.select(
        (s) => (
          entryId: s.currentEntry?.id,
          track: s.current,
          hasNext: s.canNavigate && s.hasNext,
          hasPrevious: s.canNavigate && s.hasPrevious,
        ),
      ),
    );
    final controller = ref.read(playbackProvider.notifier);
    return PlayerSurface(
      identity: state.entryId,
      track: state.track,
      label: state.track?.title ?? context.l10n.nowPlaying,
      onMinimize: () => _minimize(context),
      onLongPress: () {
        final track = ref.read(playbackProvider).current;
        if (track != null) showTrackActions(context, ref, track);
      },
      onNext: state.hasNext ? () => controller.skip(1) : null,
      onPrevious: state.hasPrevious
          ? () => controller.skip(-1, restartCurrent: false)
          : null,
      builder: (context, physics, strip, navigate) =>
          _PlayerPage(physics: physics, strip: strip, navigate: navigate),
      adjacent: controller.previewAdjacent,
    );
  }
}

class _PlayerPage extends ConsumerWidget {
  const _PlayerPage({
    required this.physics,
    required this.strip,
    required this.navigate,
  });

  final ScrollPhysics physics;
  final TrackStrip strip;
  final ValueChanged<int> navigate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final track = ref.watch(playbackProvider.select((s) => s.current));
    if (track == null) {
      return SessionPage(
        title: l.nowPlaying,
        showMiniPlayer: false,
        child: ReadingList(children: [EmptyState(title: l.queueEmpty)]),
      );
    }

    Widget artwork(double size) => TrackStripSlot(
      strip: strip,
      builder: (track, {required isCurrent}) => Center(
        child: CoverArt(
          key: ValueKey(isCurrent ? 'player-artwork' : 'preview-artwork'),
          track: track,
          size: size,
        ),
      ),
    );

    const progress = PlayerProgress();
    final transport = PlayerTransport(navigate: navigate);
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;
    final equalizerButton = IconButton(
      key: const ValueKey('open-equalizer'),
      color: secondary,
      tooltip: l.equalizer,
      onPressed: () => openScreen(context, const EqualizerScreen()),
      icon: const Icon(Icons.graphic_eq_rounded),
    );
    final queueButton = IconButton(
      key: const ValueKey('open-queue'),
      color: secondary,
      tooltip: l.queue,
      onPressed: () => openScreen(context, const QueueScreen()),
      icon: const Icon(Icons.queue_music_rounded),
    );
    return SessionPage(
      title: l.nowPlaying,
      showMiniPlayer: false,
      compactTitle: true,
      leading: IconButton(
        key: const ValueKey('minimize-player'),
        tooltip: l.minimizePlayer,
        onPressed: () => _minimize(context),
        icon: const Icon(Icons.keyboard_arrow_down_rounded),
      ),
      actions: [
        IconButton(
          key: const ValueKey('player-more'),
          tooltip: l.more,
          onPressed: () => showTrackActions(context, ref, track),
          icon: const Icon(Icons.more_horiz_rounded),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) {
          final insets = EdgeInsets.only(
            top: 12,
            bottom: 12 + MediaQuery.paddingOf(context).bottom,
          );
          final width = constraints.maxWidth;
          final height = math.max(0.0, constraints.maxHeight - insets.vertical);
          final wide = width >= 560 && width > constraints.maxHeight;
          final Widget content;
          if (wide) {
            final coverSide = math
                .min<double>(width * .4, height)
                .clamp(120.0, 400.0);
            content = ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 20, right: 8),
                    child: SizedBox.square(
                      dimension: coverSide,
                      child: artwork(coverSide),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        PlayerDetails(
                          track: track,
                          strip: strip,
                          trailing: [equalizerButton, queueButton],
                        ),
                        progress,
                        transport,
                      ],
                    ),
                  ),
                ],
              ),
            );
          } else {
            // Fixed controls plus three scaled text lines; artwork takes the
            // rest, so controls stay visible on short screens.
            final reserved =
                224 + MediaQuery.textScalerOf(context).scale(80).toDouble();
            final double cover = math
                .min<double>(math.min(width, 600) - 40, height - reserved)
                .clamp(120.0, 480.0);
            // Spread spare height between blocks, up to a point where the page
            // would stop reading as one group on tall tablets.
            final gap = ((height - cover - reserved) / 4).clamp(0.0, 40.0);
            content = ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 600,
                minHeight: math.min(height, cover + reserved + 4 * gap),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      SizedBox(height: cover, child: artwork(cover)),
                      SizedBox(height: gap),
                      PlayerDetails(track: track, strip: strip),
                    ],
                  ),
                  // Measured from the bottom, so that a longer title does not
                  // move the controls.
                  Column(
                    children: [
                      progress,
                      SizedBox(height: gap),
                      transport,
                      SizedBox(height: gap),
                      // Text and artwork sit on 20 px margins. Icon rows use 8 px
                      // because each 48 px target insets its 24 px glyph by 12.
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [equalizerButton, queueButton],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }
          return SingleChildScrollView(
            physics: physics,
            padding: insets,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: Center(child: content),
            ),
          );
        },
      ),
    );
  }
}
