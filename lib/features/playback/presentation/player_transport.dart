import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/audio_engine_failure.dart';
import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../application/playback_progress.dart';
import '../application/playback_session_controller.dart';

class PlayerTransport extends ConsumerWidget {
  const PlayerTransport({super.key, required this.navigate});
  final ValueChanged<int> navigate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playbackProvider);
    final controller = ref.read(playbackProvider.notifier);
    final canRestart = ref.watch(
      playbackPositionProvider.select((position) => position > 3),
    );
    final l = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final secondary = colors.onSurfaceVariant;
    final failure = state.failure;
    final blocked = failure != null;
    return Column(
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
        if (failure != null) _PlaybackError(failure: failure),
      ],
    );
  }
}

class _PlaybackError extends ConsumerWidget {
  const _PlaybackError({required this.failure});
  final AudioEngineFailure failure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final controller = ref.read(playbackProvider.notifier);
    return Column(
      children: [
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            switch (failure) {
              AudioEngineFailure.unsupportedSource ||
              AudioEngineFailure.unsupportedFormat ||
              AudioEngineFailure.sourceUnavailable => l.libraryUnavailable,
              AudioEngineFailure.storageUnavailable => l.storageUnavailable,
              AudioEngineFailure.outputUnavailable ||
              AudioEngineFailure.initializationFailed ||
              AudioEngineFailure.operationFailed ||
              AudioEngineFailure.disposed => l.playbackError,
            },
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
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
    );
  }
}
