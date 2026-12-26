import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_page.dart';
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

    final controls = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          track.title,
          key: ValueKey(
            displayTrack == null ? 'player-track-title' : 'preview-track-title',
          ),
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text('${track.artist} · ${track.album}'),
        const SizedBox(height: 16),
        if (displayTrack == null && state.skippedCount > 0)
          Text(
            l.skippedTracks(state.skippedCount),
            key: const ValueKey('skipped-tracks'),
          ),
        if (displayTrack == null)
          const _SeekBar()
        else
          Slider(value: 0, max: track.seconds.toDouble(), onChanged: null),
        Row(
          children: [
            Expanded(
              child: displayTrack == null
                  ? const _PlaybackTime()
                  : Text('0:00 / ${formatTime(track.seconds)}'),
            ),
            IconButton(
              key: const ValueKey('open-queue'),
              tooltip: l.queue,
              onPressed: () => openScreen(context, const QueueScreen()),
              icon: const Icon(Icons.queue_music_rounded),
            ),
            IconButton(
              key: const ValueKey('player-favorite'),
              tooltip: favorite ? l.removeFavorite : l.addFavorite,
              onPressed: () =>
                  ref.read(libraryProvider.notifier).toggleFavorite(track.id),
              icon: Icon(
                favorite ? Icons.favorite : Icons.favorite_outline,
                color: favorite ? Colors.redAccent : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 8,
          children: [
            IconButton(
              tooltip: l.shuffle,
              isSelected: state.shuffle,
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
        if (blocked) ...[
          const SizedBox(height: 16),
          Text(switch (state.failure) {
            AudioEngineFailure.unsupportedSource ||
            AudioEngineFailure.unsupportedFormat ||
            AudioEngineFailure.sourceUnavailable => l.libraryUnavailable,
            AudioEngineFailure.storageUnavailable => l.storageUnavailable,
            AudioEngineFailure.outputUnavailable ||
            AudioEngineFailure.initializationFailed ||
            AudioEngineFailure.operationFailed ||
            AudioEngineFailure.disposed => l.playbackError,
            null => '',
          }, style: TextStyle(color: Theme.of(context).colorScheme.error)),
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
    return SessionPage(
      title: l.nowPlaying,
      showMiniPlayer: false,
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
          icon: const Icon(Icons.more_horiz),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) => ReadingList(
          maxWidth: 1000,
          physics: physics,
          children: [
            if (constraints.maxWidth >= 700)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 28, top: 12),
                    child: artwork(
                      (constraints.maxWidth * .32).clamp(180, 280),
                    ),
                  ),
                  Expanded(child: controls),
                ],
              )
            else ...[
              Center(
                child: artwork((constraints.maxWidth - 64).clamp(120, 300)),
              ),
              const SizedBox(height: 24),
              controls,
            ],
          ],
        ),
      ),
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
        icon: Icons.remove_circle_outline,
      ),
      if (index > 0) (value: 'up', label: l.moveUp, icon: Icons.arrow_upward),
      if (index < state.entries.length - 1)
        (value: 'down', label: l.moveDown, icon: Icons.arrow_downward),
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
          SectionTitle(l.queue, subtitle: l.queueCaption),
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
                      icon: const Icon(Icons.more_horiz),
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
    return Text('${formatTime(position)} / ${formatTime(seconds)}');
  }
}
