import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/cover_art.dart';
import '../../../shared/widgets/input_sheet.dart';
import '../../library/application/library_controller.dart';
import '../../library/presentation/group_detail_screen.dart';
import 'playlist_actions.dart';
import 'playlist_detail_screen.dart';

typedef _Section = ({String title, int count, Widget Function(int index) item});

class PlaylistsView extends ConsumerWidget {
  const PlaylistsView({super.key});
  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final name = await askName(
      context,
      title: context.l10n.createPlaylist,
      existingNames: ref.read(libraryProvider).playlists.map((p) => p.name),
    );
    if (!context.mounted || name == null) return;
    final id = ref.read(libraryProvider.notifier).createPlaylist(name);
    openScreen(context, PlaylistDetailScreen(id: id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(
      visibleLibraryProvider.select(
        (s) => (playlists: s.playlists, index: s.index),
      ),
    );
    Track? firstTrack(Playlist playlist) =>
        state.index.lookup[playlist.trackIds.firstOrNull];
    final l = context.l10n;
    final createButton = FilledButton.icon(
      key: const ValueKey('create-playlist'),
      onPressed: () => _create(context, ref),
      icon: const Icon(Icons.add_rounded),
      label: Text(l.createPlaylist),
    );
    if (state.playlists.isEmpty && state.index.tracks.isEmpty) {
      return EmptyStatePage(
        title: l.emptyPlaylists,
        body: l.playlistCaption,
        icon: Icons.playlist_add_rounded,
        action: createButton,
      );
    }
    final albums = state.index.albums.values.toList();
    final sections = <_Section>[
      if (state.index.tracks.isNotEmpty) ...[
        (
          title: l.albums,
          count: albums.length,
          item: (index) => AlbumTile(album: albums[index]),
        ),
        _named(
          context,
          l.artists,
          Icons.person_outline_rounded,
          GroupKind.artist,
          state.index.artists.keys,
        ),
        _named(
          context,
          l.genres,
          Icons.category_outlined,
          GroupKind.genre,
          state.index.genres.keys,
        ),
      ],
    ];
    return ReadingList.builder(
      header: [
        if (state.playlists.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: _GroupLabel(l.playlistCount(state.playlists.length)),
                ),
                const SizedBox(width: 12),
                IconButton.filled(
                  key: const ValueKey('create-playlist'),
                  tooltip: l.createPlaylist,
                  style: IconButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: () => _create(context, ref),
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
          ),
        if (state.playlists.isEmpty)
          EmptyState(
            title: l.emptyPlaylists,
            body: l.playlistCaption,
            icon: Icons.playlist_add_rounded,
            action: createButton,
          )
        else ...[
          LayoutBuilder(
            builder: (context, constraints) {
              final scaled = MediaQuery.textScalerOf(context).scale(14) / 14;
              final columns = (constraints.maxWidth / (160 * scaled))
                  .floor()
                  .clamp(1, 4);
              if (columns == 1) {
                return Column(
                  children: [
                    for (final playlist in state.playlists)
                      _PlaylistCard(
                        playlist: playlist,
                        firstTrack: firstTrack(playlist),
                        compact: true,
                      ),
                  ],
                );
              }
              final width =
                  (constraints.maxWidth - (columns - 1) * 16) / columns;
              return Wrap(
                spacing: 16,
                runSpacing: 20,
                children: [
                  for (final playlist in state.playlists)
                    SizedBox(
                      width: width,
                      child: _PlaylistCard(
                        playlist: playlist,
                        firstTrack: firstTrack(playlist),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
        if (state.index.tracks.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: _GroupLabel(l.automaticCollections),
          ),
      ],
      itemCount: sections.fold(0, (rows, s) => rows + s.count + 1),
      itemBuilder: (context, index) {
        var row = index;
        for (final section in sections) {
          if (row == 0) return SectionTitle(section.title);
          if (row <= section.count) return section.item(row - 1);
          row -= section.count + 1;
        }
        return null;
      },
    );
  }

  _Section _named(
    BuildContext context,
    String title,
    IconData icon,
    GroupKind kind,
    Iterable<String> source,
  ) {
    final names = source.toList();
    return (
      title: title,
      count: names.length,
      item: (index) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon),
        title: Text(kind.label(context.l10n, names[index])),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => openScreen(
          context,
          GroupDetailScreen(name: names[index], kind: kind),
        ),
      ),
    );
  }
}

/// Introduces a group without competing with the titles inside it.
class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          letterSpacing: .6,
        ),
      ),
    );
  }
}

class _PlaylistCard extends ConsumerWidget {
  const _PlaylistCard({
    required this.playlist,
    required this.firstTrack,
    this.compact = false,
  });
  final Playlist playlist;
  final Track? firstTrack;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final title = Text(playlist.name, style: theme.textTheme.titleMedium);
    final count = Text(
      context.l10n.songCount(playlist.trackIds.length),
      style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
    );
    void open() => openScreen(context, PlaylistDetailScreen(id: playlist.id));
    void showActions() => showPlaylistActions(context, ref, playlist);
    return Card(
      key: ValueKey('playlist-${playlist.id}'),
      clipBehavior: Clip.antiAlias,
      child: compact
          ? ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: CoverArt(
                track: firstTrack,
                cover: playlist.cover,
                size: 48,
              ),
              title: title,
              subtitle: count,
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: open,
              onLongPress: showActions,
            )
          : InkWell(
              onTap: open,
              onLongPress: showActions,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: LayoutBuilder(
                        builder: (context, constraints) => CoverArt(
                          track: firstTrack,
                          cover: playlist.cover,
                          size: constraints.maxWidth,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    title,
                    const SizedBox(height: 4),
                    count,
                  ],
                ),
              ),
            ),
    );
  }
}
