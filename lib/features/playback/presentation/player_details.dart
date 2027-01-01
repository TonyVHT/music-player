import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../library/application/library_controller.dart';
import '../application/playback_session_controller.dart';

class PlayerDetails extends ConsumerWidget {
  const PlayerDetails({
    super.key,
    required this.track,
    this.isPreview = false,
    this.trailing = const [],
  });
  final Track track;
  final bool isPreview;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final favorite = ref.watch(
      libraryProvider.select((s) => s.favorites.contains(track.id)),
    );
    final skippedCount = ref.watch(
      playbackProvider.select((s) => s.skippedCount),
    );
    return Padding(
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
                    isPreview ? 'preview-track-title' : 'player-track-title',
                  ),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${context.l10n.artistLabel(track.artist)} · '
                  '${context.l10n.albumLabel(track.album)}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                if (!isPreview && skippedCount > 0)
                  Text(
                    l.skippedTracks(skippedCount),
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
          ...trailing,
        ],
      ),
    );
  }
}
