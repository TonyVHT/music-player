import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/cover_art.dart';
import '../../../shared/widgets/cover_tile.dart';
import '../../../shared/widgets/input_sheet.dart';
import '../../library/application/library_controller.dart';
import '../../library/presentation/group_detail_screen.dart';
import 'playlist_actions.dart';
import 'playlist_detail_screen.dart';

typedef _Section = ({String title, int count, Widget Function(int index) item});

Future<void> createPlaylist(BuildContext context, WidgetRef ref) async {
  final name = await askName(
    context,
    title: context.l10n.createPlaylist,
    existingNames: ref.read(libraryProvider).playlists.map((p) => p.name),
  );
  if (!context.mounted || name == null) return;
  final id = ref.read(libraryProvider.notifier).createPlaylist(name);
  openScreen(context, PlaylistDetailScreen(id: id));
}

class PlaylistsView extends ConsumerWidget {
  const PlaylistsView({super.key});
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
      onPressed: () => createPlaylist(context, ref),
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
            child: _GroupLabel(l.playlistCount(state.playlists.length)),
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
              final columns = coverColumns(context, constraints.maxWidth);
              if (columns == 1) {
                return Column(
                  children: [
                    for (final playlist in state.playlists)
                      PlaylistTile(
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
                children: [
                  for (final playlist in state.playlists)
                    SizedBox(
                      width: width,
                      child: PlaylistTile(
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

class PlaylistTile extends ConsumerWidget {
  const PlaylistTile({
    super.key,
    required this.playlist,
    required this.firstTrack,
    this.compact = false,
  });
  final Playlist playlist;
  final Track? firstTrack;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = context.l10n.songCount(playlist.trackIds.length);
    final key = ValueKey('playlist-${playlist.id}');
    CoverArt cover(double size) =>
        CoverArt(track: firstTrack, cover: playlist.cover, size: size);
    void open() => openScreen(context, PlaylistDetailScreen(id: playlist.id));
    void showActions() => showPlaylistActions(context, ref, playlist);
    return compact
        ? ListTile(
            key: key,
            contentPadding: const EdgeInsets.symmetric(vertical: 4),
            leading: cover(48),
            title: Text(playlist.name),
            subtitle: Text(count),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: open,
            onLongPress: showActions,
          )
        : CoverTile(
            key: key,
            cover: cover,
            title: playlist.name,
            subtitle: count,
            onTap: open,
            onMore: showActions,
          );
  }
}
