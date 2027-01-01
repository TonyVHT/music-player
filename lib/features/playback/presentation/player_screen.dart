import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_page.dart';
import '../../../core/music/music_models.dart';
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
          title: s.current?.title,
          hasNext: s.canNavigate && s.hasNext,
          hasPrevious: s.canNavigate && s.hasPrevious,
        ),
      ),
    );
    final controller = ref.read(playbackProvider.notifier);
    return PlayerSurface(
      identity: state.entryId,
      label: state.title ?? context.l10n.nowPlaying,
      onMinimize: () => _minimize(context),
      onLongPress: () {
        final track = ref.read(playbackProvider).current;
        if (track != null) showTrackActions(context, ref, track);
      },
      onNext: state.hasNext ? () => controller.skip(1) : null,
      onPrevious: state.hasPrevious
          ? () => controller.skip(-1, restartCurrent: false)
          : null,
      builder: (context, physics, navigate) =>
          _PlayerPage(physics: physics, navigate: navigate),
      previewBuilder: (context, direction) {
        final track = controller.previewAdjacent(direction);
        return track == null
            ? null
            : _PlayerPage(
                displayTrack: track,
                physics: const NeverScrollableScrollPhysics(),
                navigate: (_) {},
              );
      },
    );
  }
}

class _PlayerPage extends ConsumerWidget {
  const _PlayerPage({
    required this.physics,
    required this.navigate,
    this.displayTrack,
  });

  final ScrollPhysics physics;
  final ValueChanged<int> navigate;

  /// Neighboring track shown while swiping; null follows the current one.
  final Track? displayTrack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final current = ref.watch(playbackProvider.select((s) => s.current));
    final track = displayTrack ?? current;
    if (track == null) {
      return SessionPage(
        title: l.nowPlaying,
        showMiniPlayer: false,
        child: ReadingList(children: [EmptyState(title: l.queueEmpty)]),
      );
    }
    final isPreview = displayTrack != null;

    Widget artwork(double size) => CoverArt(
      key: ValueKey(isPreview ? 'preview-artwork' : 'player-artwork'),
      track: track,
      size: size,
    );

    final progress = PlayerProgress(preview: displayTrack);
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
            content = ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 20, right: 8),
                    child: artwork(
                      math.min<double>(width * .4, height).clamp(120.0, 400.0),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        PlayerDetails(
                          track: track,
                          isPreview: isPreview,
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
            content = ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 600,
                // Spread spare height between blocks, up to a point where the
                // page would stop reading as one group on tall tablets.
                minHeight: math.min(height, cover + reserved + 160),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  artwork(cover),
                  PlayerDetails(track: track, isPreview: isPreview),
                  progress,
                  transport,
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
