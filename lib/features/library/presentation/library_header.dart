import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/navigation.dart';
import '../../../app/preferences.dart';
import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/cover_art.dart';
import '../../playback/application/playback_session_controller.dart';
import 'group_detail_screen.dart';

class LastPlayedCard extends ConsumerWidget {
  const LastPlayedCard({super.key, required this.track});
  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Card(
      key: const ValueKey('library-recent'),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            key: const ValueKey('resume-last'),
            onTap: () {
              if (ref.read(playbackProvider.notifier).resumeLast()) {
                openPlayer(context, ref);
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CoverArt(track: track, size: 96),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.lastPlayed,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          track.title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(l.artistLabel(track.artist)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.play_arrow_rounded),
                            const SizedBox(width: 4),
                            Expanded(child: Text(l.resumeSong)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            key: const ValueKey('open-last-album'),
            leading: const Icon(Icons.album_outlined),
            title: Text(l.openAlbum),
            subtitle: Text(l.albumLabel(track.album)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => openScreen(
              context,
              GroupDetailScreen(
                name: track.album,
                kind: GroupKind.album,
                albumId: track.albumId,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LibraryToolbar extends ConsumerWidget {
  const LibraryToolbar({
    super.key,
    required this.songCount,
    required this.onSort,
  });
  final int songCount;
  final VoidCallback onSort;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final layout = ref.watch(
      preferencesProvider.select((p) => p.libraryLayout),
    );
    return Row(
      children: [
        Expanded(
          child: Text(
            l.songCount(songCount),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        IconButton(
          key: const ValueKey('toggle-library-layout'),
          tooltip: layout == LibraryLayout.list ? l.gridView : l.listView,
          onPressed: () => ref
              .read(preferencesProvider.notifier)
              .setLibraryLayout(
                layout == LibraryLayout.list
                    ? LibraryLayout.grid
                    : LibraryLayout.list,
              ),
          icon: Icon(
            layout == LibraryLayout.list
                ? Icons.grid_view_rounded
                : Icons.view_list_rounded,
          ),
        ),
        IconButton(
          tooltip: l.sort,
          onPressed: onSort,
          icon: const Icon(Icons.sort_rounded),
        ),
      ],
    );
  }
}
