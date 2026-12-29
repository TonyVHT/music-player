import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_page.dart';
import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/cover_art.dart';
import '../../../shared/widgets/input_sheet.dart';
import '../../../shared/widgets/reorderable_reading_list.dart';
import '../../library/application/library_controller.dart';
import '../../library/presentation/cover_options.dart';
import '../../library/presentation/group_detail_screen.dart';
import '../../playback/presentation/playback_widgets.dart';
import 'select_songs_screen.dart';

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
                  child: Semantics(
                    header: true,
                    child: Text(
                      l.playlistCount(state.playlists.length),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        letterSpacing: .6,
                      ),
                    ),
                  ),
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
        if (state.index.tracks.isNotEmpty) SectionTitle(l.automaticCollections),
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

class _PlaylistCard extends StatelessWidget {
  const _PlaylistCard({
    required this.playlist,
    required this.firstTrack,
    this.compact = false,
  });
  final Playlist playlist;
  final Track? firstTrack;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = Text(playlist.name, style: theme.textTheme.titleMedium);
    final count = Text(
      context.l10n.songCount(playlist.trackIds.length),
      style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
    );
    void open() => openScreen(context, PlaylistDetailScreen(id: playlist.id));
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
            )
          : InkWell(
              onTap: open,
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

class PlaylistDetailScreen extends ConsumerWidget {
  const PlaylistDetailScreen({super.key, required this.id});
  final String id;

  Future<void> _actions(
    BuildContext context,
    WidgetRef ref,
    Playlist playlist,
  ) async {
    final l = context.l10n;
    final action = await chooseOption(context, playlist.name, [
      (value: 'rename', label: l.rename, icon: Icons.edit_outlined),
      (value: 'cover', label: l.changeCover, icon: Icons.image_outlined),
      (value: 'delete', label: l.delete, icon: Icons.delete_outline_rounded),
    ]);
    if (!context.mounted || action == null) return;
    if (action == 'rename') {
      final name = await askName(
        context,
        title: l.rename,
        initialValue: playlist.name,
        existingNames: ref
            .read(libraryProvider)
            .playlists
            .where((p) => p.id != id)
            .map((p) => p.name),
      );
      if (!context.mounted || name == null) return;
      ref.read(libraryProvider.notifier).renamePlaylist(id, name);
    } else if (action == 'cover') {
      final library = ref.read(libraryProvider.notifier);
      await changeCover(
        context,
        ref,
        current: playlist.cover,
        onChanged: (cover) => library.setPlaylistCover(id, cover),
      );
    } else {
      final confirmed = await confirmAction(
        context,
        l.delete,
        l.deletePlaylistBody,
      );
      if (!context.mounted || !confirmed) return;
      ref.read(libraryProvider.notifier).deletePlaylist(id);
      Navigator.of(context).pop();
    }
  }

  Future<void> _trackActions(
    BuildContext context,
    WidgetRef ref,
    Playlist playlist,
    int index,
    Track track,
  ) async {
    final l = context.l10n;
    final action = await chooseOption(context, track.title, [
      (
        value: 'remove',
        label: l.removePlaylistTrack,
        icon: Icons.remove_circle_outline_rounded,
      ),
      if (index > 0)
        (value: 'up', label: l.moveUp, icon: Icons.arrow_upward_rounded),
      if (index < playlist.entries.length - 1)
        (value: 'down', label: l.moveDown, icon: Icons.arrow_downward_rounded),
    ]);
    if (!context.mounted || action == null) return;
    final controller = ref.read(libraryProvider.notifier);
    if (action == 'remove') {
      controller.removePlaylistTrack(id, index);
    } else {
      controller.movePlaylistTrack(
        id,
        index,
        index + (action == 'up' ? -1 : 1),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(
      visibleLibraryProvider.select(
        (s) => (playlists: s.playlists, lookup: s.lookup),
      ),
    );
    final matches = state.playlists.where((p) => p.id == id);
    final playlist = matches.isEmpty ? null : matches.first;
    final l = context.l10n;
    if (playlist == null) {
      return SessionPage(
        title: l.playlists,
        child: ReadingList(children: [EmptyState(title: l.emptyPlaylist)]),
      );
    }
    final tracks = <Track>[];
    final playableIndices = <int>[];
    for (final entry in playlist.entries) {
      playableIndices.add(tracks.length);
      final track = state.lookup[entry.trackId];
      if (track != null) tracks.add(track);
    }
    return SessionPage(
      title: playlist.name,
      actions: [
        IconButton(
          tooltip: l.more,
          onPressed: () => _actions(context, ref, playlist),
          icon: const Icon(Icons.more_horiz_rounded),
        ),
      ],
      child: ReorderableReadingList(
        onMove: (from, to) =>
            ref.read(libraryProvider.notifier).movePlaylistTrack(id, from, to),
        header: [
          Center(
            child: CoverArt(
              track: tracks.firstOrNull,
              cover: playlist.cover,
              size: 160,
            ),
          ),
          SectionTitle(playlist.name, subtitle: l.songCount(tracks.length)),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                onPressed: tracks.isEmpty
                    ? null
                    : () => playTrack(context, ref, tracks, tracks.first),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(l.play),
              ),
              OutlinedButton.icon(
                key: const ValueKey('add-songs'),
                onPressed: () =>
                    openScreen(context, SelectSongsScreen(playlistId: id)),
                icon: const Icon(Icons.add_rounded),
                label: Text(l.addSongs),
              ),
            ],
          ),
          if (tracks.isEmpty) EmptyState(title: l.emptyPlaylist),
        ],
        itemCount: playlist.entries.length,
        itemBuilder: (context, index) {
          final entry = playlist.entries[index];
          final track = state.lookup[entry.trackId];
          final controller = ref.read(libraryProvider.notifier);
          if (track == null) {
            return UnavailableTrackTile(
              key: ValueKey(entry.id),
              removeLabel: l.removePlaylistTrack,
              onRemove: () => controller.removePlaylistTrack(id, index),
            );
          }
          void showActions() =>
              _trackActions(context, ref, playlist, index, track);
          return TrackTile(
            key: ValueKey(entry.id),
            track: track,
            onTap: () => playTrack(
              context,
              ref,
              tracks,
              track,
              selectedIndex: playableIndices[index],
            ),
            onMore: showActions,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l.more,
                  icon: const Icon(Icons.more_horiz_rounded),
                  onPressed: showActions,
                ),
                TrackDragHandle(
                  key: ValueKey('playlist-drag-${entry.id}'),
                  index: index,
                  title: track.title,
                  onMoveUp: index == 0
                      ? null
                      : () =>
                            controller.movePlaylistTrack(id, index, index - 1),
                  onMoveDown: index == playlist.entries.length - 1
                      ? null
                      : () =>
                            controller.movePlaylistTrack(id, index, index + 1),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
