import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_page.dart';
import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/input_sheet.dart';
import '../../../shared/widgets/reorderable_reading_list.dart';
import '../application/playback_session_controller.dart';
import 'playback_widgets.dart';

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
        itemCount: state.entries.length,
        itemBuilder: (context, index) {
          final entry = state.entries[index];
          final track = state.lookup[entry.trackId];
          if (track == null) {
            return UnavailableTrackTile(
              key: ValueKey(entry.id),
              removeLabel: l.removeQueue,
              onRemove: () => controller.removeQueue(index),
            );
          }
          return TrackTile(
            key: ValueKey(entry.id),
            track: track,
            onTap: () => controller.selectQueue(index),
            onMore: () => _actions(context, ref, index, track),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l.more,
                  icon: const Icon(Icons.more_horiz_rounded),
                  onPressed: () => _actions(context, ref, index, track),
                ),
                TrackDragHandle(
                  key: ValueKey('queue-drag-${entry.id}'),
                  index: index,
                  title: track.title,
                  onMoveUp: index == 0
                      ? null
                      : () => controller.moveQueue(index, index - 1),
                  onMoveDown: index == state.entries.length - 1
                      ? null
                      : () => controller.moveQueue(index, index + 1),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
