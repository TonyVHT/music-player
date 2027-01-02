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
    final failure = state.failure;
    final blocked = failure != null;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ModeButton(
                label: l.shuffle,
                icon: Icons.shuffle_rounded,
                isOn: state.shuffle,
                onPressed: controller.toggleShuffle,
              ),
              IconButton(
                key: const ValueKey('player-previous'),
                tooltip: l.previous,
                // Does not look disabled for the instant a song takes to open.
                disabledColor: state.isOpening ? colors.onSurface : null,
                onPressed:
                    state.canNavigate &&
                        (state.hasPrevious || (!blocked && !state.isOpening))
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
                  message: state.isPlayIntended ? l.pause : l.play,
                  child: Icon(
                    state.isPlayIntended
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 42,
                    semanticLabel: state.isPlayIntended ? l.pause : l.play,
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
              _ModeButton(
                label: switch (state.repeat) {
                  PlaybackRepeatMode.off => l.repeatOff,
                  PlaybackRepeatMode.queue => l.repeatAll,
                  PlaybackRepeatMode.one => l.repeatOne,
                },
                icon: state.repeat == PlaybackRepeatMode.one
                    ? Icons.repeat_one_rounded
                    : Icons.repeat_rounded,
                isOn: state.repeat != PlaybackRepeatMode.off,
                onPressed: controller.cycleRepeat,
              ),
            ],
          ),
        ),
        if (failure != null) _PlaybackError(failure: failure),
      ],
    );
  }
}

/// A dot marks the active mode, so its state does not depend on color.
class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.label,
    required this.icon,
    required this.isOn,
    required this.onPressed,
  });
  final String label;
  final IconData icon;
  final bool isOn;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: label,
      isSelected: isOn,
      color: isOn ? colors.primary : colors.onSurfaceVariant,
      onPressed: onPressed,
      icon: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Icon(icon),
          if (isOn)
            Positioned(
              bottom: -8,
              child: Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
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
