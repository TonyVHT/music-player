import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_page.dart';
import '../../../app/theme.dart';
import '../../../core/audio/audio_engine_failure.dart';
import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/input_sheet.dart';
import '../../../shared/widgets/reorderable_reading_list.dart';
import '../../library/application/library_controller.dart';
import '../../playback/presentation/playback_widgets.dart';
import '../application/playback_session_controller.dart';
import 'player_surface.dart';
import 'sound_screens.dart';
import 'track_actions.dart';

class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playbackProvider);
    final controller = ref.read(playbackProvider.notifier);
    void minimize() {
      if (Navigator.of(context).canPop()) Navigator.of(context).pop();
    }

    void more() {
      final track = ref.read(playbackProvider).current;
      if (track == null) return;
      showTrackActions(
        context,
        ref,
        track,
        onEqualizer: () => openScreen(context, const EqualizerScreen()),
      );
    }

    return PlayerSurface(
      identity: state.currentEntry?.id,
      label: state.current?.title ?? context.l10n.nowPlaying,
      onMinimize: minimize,
      onLongPress: more,
      onNext: state.canNavigate && state.hasNext
          ? () => controller.skip(1)
          : null,
      onPrevious: state.canNavigate && state.hasPrevious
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
  final Track? displayTrack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playbackProvider);
    final l = context.l10n;
    final track = displayTrack ?? state.current;
    final controller = ref.read(playbackProvider.notifier);
    if (track == null) {
      return SessionPage(
        title: l.nowPlaying,
        showMiniPlayer: false,
        child: ReadingList(children: [EmptyState(title: l.queueEmpty)]),
      );
    }
    final colors = Theme.of(context).colorScheme;
    final secondary = colors.onSurfaceVariant;
    final favorite = ref.watch(
      libraryProvider.select((s) => s.favorites.contains(track.id)),
    );
    final canRestart = ref.watch(
      playbackPositionProvider.select((position) => position > 3),
    );
    final blocked = state.failure != null;
    void minimize() {
      if (Navigator.of(context).canPop()) Navigator.of(context).pop();
    }

    void more() => showTrackActions(
      context,
      ref,
      track,
      onEqualizer: () => openScreen(context, const EqualizerScreen()),
    );

    Widget artwork(double size) => CoverArt(
      key: ValueKey(
        displayTrack == null ? 'player-artwork' : 'preview-artwork',
      ),
      art: track.art,
      size: size,
    );

    // Text and artwork sit on 20 px margins. Icon rows use 8 px because each
    // 48 px target already insets its 24 px glyph by 12.
    const textMargin = EdgeInsets.symmetric(horizontal: 20);
    const iconMargin = EdgeInsets.symmetric(horizontal: 8);
    Widget details([Widget? trailing]) => Padding(
      padding: const EdgeInsets.only(left: 20, right: 8, top: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  track.title,
                  key: ValueKey(
                    displayTrack == null
                        ? 'player-track-title'
                        : 'preview-track-title',
                  ),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${track.artist} · ${track.album}',
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: secondary),
                ),
                if (displayTrack == null && state.skippedCount > 0)
                  Text(
                    l.skippedTracks(state.skippedCount),
                    key: const ValueKey('skipped-tracks'),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            key: const ValueKey('player-favorite'),
            tooltip: favorite ? l.removeFavorite : l.addFavorite,
            onPressed: () =>
                ref.read(libraryProvider.notifier).toggleFavorite(track.id),
            icon: Icon(
              favorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_outline_rounded,
              color: favorite ? Theme.of(context).colorScheme.favorite : null,
            ),
          ),
          ?trailing,
        ],
      ),
    );
    final progress = Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context)
              .copyWith(trackShape: const _SeekTrackShape()),
          child: displayTrack == null
              ? const _SeekBar()
              : Slider(
                  value: 0,
                  max: track.seconds.toDouble(),
                  onChanged: null,
                ),
        ),
        Padding(
          padding: textMargin,
          child: displayTrack == null
              ? const _PlaybackTime()
              : _TimeLabels(position: 0, duration: track.seconds),
        ),
      ],
    );
    final transport = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: l.shuffle,
                isSelected: state.shuffle,
                color: state.shuffle ? colors.primary : secondary,
                selectedIcon: const Icon(Icons.shuffle_on_rounded),
                onPressed: controller.toggleShuffle,
                icon: const Icon(Icons.shuffle_rounded),
              ),
              IconButton(
                key: const ValueKey('player-previous'),
                tooltip: l.previous,
                onPressed:
                    state.canNavigate &&
                        !state.isOpening &&
                        (state.hasPrevious || !blocked)
                    ? () {
                        if (!blocked && (!state.hasPrevious || canRestart)) {
                          controller.skip(-1);
                        } else {
                          navigate(-1);
                        }
                      }
                    : null,
                icon: const Icon(Icons.skip_previous_rounded, size: 36),
              ),
              FilledButton(
                key: const ValueKey('player-play'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(72, 72),
                  shape: const CircleBorder(),
                  padding: EdgeInsets.zero,
                ),
                onPressed: blocked ? null : controller.togglePlay,
                child: Tooltip(
                  message: state.playing ? l.pause : l.play,
                  child: Icon(
                    state.playing
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 42,
                    semanticLabel: state.playing ? l.pause : l.play,
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('player-next'),
                tooltip: l.next,
                onPressed: state.hasNext && state.canNavigate
                    ? () => navigate(1)
                    : null,
                icon: const Icon(Icons.skip_next_rounded, size: 36),
              ),
              IconButton(
                tooltip: switch (state.repeat) {
                  PlaybackRepeatMode.off => l.repeatOff,
                  PlaybackRepeatMode.queue => l.repeatAll,
                  PlaybackRepeatMode.one => l.repeatOne,
                },
                isSelected: state.repeat != PlaybackRepeatMode.off,
                color: state.repeat != PlaybackRepeatMode.off
                    ? colors.primary
                    : secondary,
                selectedIcon: Icon(
                  state.repeat == PlaybackRepeatMode.one
                      ? Icons.repeat_one_rounded
                      : Icons.repeat_on_rounded,
                ),
                onPressed: controller.cycleRepeat,
                icon: Icon(
                  state.repeat == PlaybackRepeatMode.one
                      ? Icons.repeat_one_rounded
                      : Icons.repeat_rounded,
                ),
              ),
            ],
          ),
        ),
        if (blocked) ...[
          const SizedBox(height: 16),
          Padding(
            padding: textMargin,
            child: Text(
              switch (state.failure) {
                AudioEngineFailure.unsupportedSource ||
                AudioEngineFailure.unsupportedFormat ||
                AudioEngineFailure.sourceUnavailable => l.libraryUnavailable,
                AudioEngineFailure.storageUnavailable => l.storageUnavailable,
                AudioEngineFailure.outputUnavailable ||
                AudioEngineFailure.initializationFailed ||
                AudioEngineFailure.operationFailed ||
                AudioEngineFailure.disposed => l.playbackError,
                null => '',
              },
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.error),
            ),
          ),
          TextButton(
            onPressed: () {
              if (!controller.retry()) {
                notice(
                  context,
                  ref.read(playbackProvider).failure ==
                          AudioEngineFailure.storageUnavailable
                      ? l.storageUnavailable
                      : l.libraryUnavailable,
                );
              }
            },
            child: Text(l.retry),
          ),
        ],
      ],
    );
    final queueButton = IconButton(
      key: const ValueKey('open-queue'),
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
        onPressed: minimize,
        icon: const Icon(Icons.keyboard_arrow_down_rounded),
      ),
      actions: [
        IconButton(
          key: const ValueKey('player-more'),
          tooltip: l.more,
          onPressed: more,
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
                      children: [details(queueButton), progress, transport],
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
                  details(),
                  progress,
                  transport,
                  Padding(
                    padding: iconMargin,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: queueButton,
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

/// Aligns the track with the page's text margin while keeping the slider's
/// full 48 px touch height.
class _SeekTrackShape extends RoundedRectSliderTrackShape {
  const _SeekTrackShape();

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final height = sliderTheme.trackHeight!;
    return Rect.fromLTWH(
      offset.dx + 20,
      offset.dy + (parentBox.size.height - height) / 2,
      parentBox.size.width - 40,
      height,
    );
  }
}

class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key});

  Future<void> _actions(
    BuildContext context,
    WidgetRef ref,
    int index,
    Track track,
  ) async {
    final l = context.l10n;
    final state = ref.read(playbackProvider);
    final action = await chooseOption(context, track.title, [
      (
        value: 'remove',
        label: l.removeQueue,
        icon: Icons.remove_circle_outline_rounded,
      ),
      if (index > 0)
        (value: 'up', label: l.moveUp, icon: Icons.arrow_upward_rounded),
      if (index < state.entries.length - 1)
        (value: 'down', label: l.moveDown, icon: Icons.arrow_downward_rounded),
    ]);
    if (!context.mounted || action == null) return;
    final controller = ref.read(playbackProvider.notifier);
    if (action == 'remove') {
      controller.removeQueue(index);
    } else {
      controller.moveQueue(index, index + (action == 'up' ? -1 : 1));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playbackProvider);
    final controller = ref.read(playbackProvider.notifier);
    final l = context.l10n;
    return SessionPage(
      title: l.queue,
      child: ReorderableReadingList(
        header: [
          Text(
            l.queueCaption,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          if (state.entries.isEmpty) EmptyState(title: l.queueEmpty),
        ],
        onMove: controller.moveQueue,
        children: [
          for (var i = 0; i < state.entries.length; i++)
            if (state.lookup[state.entries[i].trackId] case final Track track)
              TrackTile(
                key: ValueKey(state.entries[i].id),
                track: track,
                collection: state.lookup.values.toList(),
                onTap: () => controller.selectQueue(i),
                onMore: () => _actions(context, ref, i, track),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: l.more,
                      icon: const Icon(Icons.more_horiz_rounded),
                      onPressed: () => _actions(context, ref, i, track),
                    ),
                    TrackDragHandle(
                      key: ValueKey('queue-drag-${state.entries[i].id}'),
                      index: i,
                      title: track.title,
                      onMoveUp: i == 0
                          ? null
                          : () => controller.moveQueue(i, i - 1),
                      onMoveDown: i == state.entries.length - 1
                          ? null
                          : () => controller.moveQueue(i, i + 1),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class _SeekBar extends ConsumerStatefulWidget {
  const _SeekBar();
  @override
  ConsumerState<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends ConsumerState<_SeekBar> {
  double? _draft;
  String? _entryId;
  bool _dragCancelled = false;

  @override
  Widget build(BuildContext context) {
    ref.listen(
      playbackProvider.select(
        (s) => (s.currentEntry?.id, s.isOpening, s.failure),
      ),
      (_, _) {
        if (_draft != null) {
          setState(() {
            _draft = null;
            _entryId = null;
            _dragCancelled = true;
          });
        }
      },
    );
    final duration = ref.watch(playbackDurationProvider);
    final seconds = duration > 0 ? duration : 1;
    final selected = ref.watch(
      playbackProvider.select(
        (s) =>
            (id: s.currentEntry?.id, blocked: s.failure != null || s.isOpening),
      ),
    );
    final position = ref.watch(playbackPositionProvider);
    final value = (_draft ?? position.toDouble())
        .clamp(0, seconds.toDouble())
        .toDouble();
    return Slider(
      key: const ValueKey('playback-slider'),
      value: value,
      max: seconds.toDouble(),
      divisions: seconds,
      label: formatTime(value.round()),
      semanticFormatterCallback: (value) =>
          '${context.l10n.progress}: ${formatTime(value.round())}',
      onChangeStart: selected.blocked
          ? null
          : (value) => setState(() {
              _entryId = selected.id;
              _draft = value;
              _dragCancelled = false;
            }),
      onChanged: selected.blocked
          ? null
          : (value) {
              if (_dragCancelled) return;
              if (_draft == null) {
                // Keyboard and semantic adjustments are discrete seek actions.
                ref.read(playbackProvider.notifier).seek(value.round());
              } else {
                setState(() => _draft = value);
              }
            },
      onChangeEnd: selected.blocked
          ? null
          : (value) {
              final sameEntry =
                  _entryId == ref.read(playbackProvider).currentEntry?.id;
              setState(() {
                _draft = null;
                _entryId = null;
                _dragCancelled = false;
              });
              if (sameEntry) {
                ref.read(playbackProvider.notifier).seek(value.round());
              }
            },
    );
  }
}

class _PlaybackTime extends ConsumerWidget {
  const _PlaybackTime();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seconds = ref.watch(playbackDurationProvider);
    final position = ref.watch(playbackPositionProvider);
    return _TimeLabels(position: position, duration: seconds);
  }
}

class _TimeLabels extends StatelessWidget {
  const _TimeLabels({required this.position, required this.duration});
  final int position, duration;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      // Equal-width digits keep the label still while time advances.
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(formatTime(position), style: style),
        Text(formatTime(duration), style: style),
      ],
    );
  }
}
