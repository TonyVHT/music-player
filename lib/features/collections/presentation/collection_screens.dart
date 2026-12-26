import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_page.dart';
import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/filter_chips.dart';
import '../../../shared/widgets/input_sheet.dart';
import '../../../shared/widgets/reorderable_reading_list.dart';
import '../../../shared/widgets/search_field.dart';
import '../../library/application/library_controller.dart';
import '../../library/presentation/library_screens.dart';
import '../../playback/presentation/playback_widgets.dart';
import '../../playback/presentation/track_actions.dart';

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
        (s) => (playlists: s.playlists, tracks: s.tracks, albums: s.albums),
      ),
    );
    final l = context.l10n;
    return ReadingList(
      children: [
        Text(
          l.playlistCaption,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const ValueKey('create-playlist'),
          onPressed: () => _create(context, ref),
          icon: const Icon(Icons.add_rounded),
          label: Text(l.createPlaylist),
        ),
        SectionTitle(l.yourPlaylists),
        if (state.playlists.isEmpty) EmptyState(title: l.emptyPlaylists),
        for (final playlist in state.playlists)
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: const Icon(Icons.queue_music_rounded, size: 32),
              title: Text(playlist.name),
              subtitle: Text(l.songCount(playlist.trackIds.length)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () =>
                  openScreen(context, PlaylistDetailScreen(id: playlist.id)),
            ),
          ),
        if (state.tracks.isNotEmpty) ...[
          SectionTitle(l.automaticCollections),
          SectionTitle(l.albums),
          for (final album in state.albums.values) AlbumTile(album: album),
          for (final group in [
            (
              kind: GroupKind.artist,
              label: l.artists,
              icon: Icons.person_outline_rounded,
              names: state.tracks.map((track) => track.artist).toSet(),
            ),
            (
              kind: GroupKind.genre,
              label: l.genres,
              icon: Icons.category_outlined,
              names: state.tracks.map((track) => track.genre).toSet(),
            ),
          ]) ...[
            SectionTitle(group.label),
            for (final name in group.names)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(group.icon),
                title: Text(name),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => openScreen(
                  context,
                  GroupDetailScreen(name: name, kind: group.kind),
                ),
              ),
          ],
        ],
      ],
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
              art: tracks.isEmpty ? 1 : tracks.first.art,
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
        children: [
          for (var i = 0; i < playlist.entries.length; i++)
            if (state.lookup[playlist.entries[i].trackId]
                case final Track track)
              TrackTile(
                key: ValueKey(playlist.entries[i].id),
                track: track,
                onTap: () => playTrack(
                  context,
                  ref,
                  tracks,
                  track,
                  selectedIndex: playableIndices[i],
                ),
                collection: tracks,
                onMore: () => _trackActions(context, ref, playlist, i, track),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: l.more,
                      icon: const Icon(Icons.more_horiz_rounded),
                      onPressed: () =>
                          _trackActions(context, ref, playlist, i, track),
                    ),
                    TrackDragHandle(
                      key: ValueKey('playlist-drag-${playlist.entries[i].id}'),
                      index: i,
                      title: track.title,
                      onMoveUp: i == 0
                          ? null
                          : () => ref
                                .read(libraryProvider.notifier)
                                .movePlaylistTrack(id, i, i - 1),
                      onMoveDown: i == playlist.entries.length - 1
                          ? null
                          : () => ref
                                .read(libraryProvider.notifier)
                                .movePlaylistTrack(id, i, i + 1),
                    ),
                  ],
                ),
              )
            else
              ListTile(
                key: ValueKey(playlist.entries[i].id),
                leading: const Icon(Icons.music_off_outlined),
                title: Text(l.libraryUnavailable),
                trailing: IconButton(
                  tooltip: l.removePlaylistTrack,
                  onPressed: () => ref
                      .read(libraryProvider.notifier)
                      .removePlaylistTrack(id, i),
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                ),
              ),
        ],
      ),
    );
  }
}

class SelectSongsScreen extends ConsumerStatefulWidget {
  const SelectSongsScreen({super.key, required this.playlistId});
  final String playlistId;
  @override
  ConsumerState<SelectSongsScreen> createState() => _SelectSongsScreenState();
}

class _SelectSongsScreenState extends ConsumerState<SelectSongsScreen> {
  final _selected = <String>{};
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.addListener(_queryChanged);
  }

  void _queryChanged() => setState(() {});

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final tracks = ref
        .watch(visibleTracksProvider)
        .where(
          (t) =>
              searchable('${t.title} ${t.artist} ${t.album}')
                  .contains(searchable(_search.text)),
        )
        .toList();
    return SessionPage(
      title: l.selectSongs,
      child: ReadingList(
        children: [
          SearchField(controller: _search, hint: l.searchHint),
          const SizedBox(height: 12),
          FilledButton(
            key: const ValueKey('confirm-add-songs'),
            onPressed: _selected.isEmpty
                ? null
                : () {
                    final added = ref
                        .read(libraryProvider.notifier)
                        .addTracks(widget.playlistId, _selected);
                    if (added) {
                      Navigator.pop(context);
                    } else {
                      notice(context, l.playlistLimit);
                    }
                  },
            child: Text(l.addSelected),
          ),
          if (tracks.isEmpty) EmptyState(title: l.noResults),
          for (final track in tracks)
            CheckboxListTile(
              key: ValueKey('select-${track.id}'),
              contentPadding: EdgeInsets.zero,
              value: _selected.contains(track.id),
              title: Text(track.title),
              subtitle: Text(track.artist),
              onChanged: (value) => setState(() {
                if (value == true) {
                  _selected.add(track.id);
                } else {
                  _selected.remove(track.id);
                }
              }),
            ),
        ],
      ),
    );
  }
}

class FavoritesView extends ConsumerStatefulWidget {
  const FavoritesView({super.key});
  @override
  ConsumerState<FavoritesView> createState() => _FavoritesViewState();
}

class _FavoritesViewState extends ConsumerState<FavoritesView> {
  bool _albums = false;
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(
      visibleLibraryProvider.select(
        (s) => (
          tracks: s.tracks,
          favorites: s.favorites,
          favoriteAlbums: s.favoriteAlbums,
          albums: s.albums,
        ),
      ),
    );
    final l = context.l10n;
    final tracks = state.tracks
        .where((t) => state.favorites.contains(t.id))
        .toList();
    final albums = [
      for (final id in state.favoriteAlbums)
        if (state.albums[id] case final Album album) album,
    ];
    return ReadingList(
      children: [
        FilterChips(
          options: [
            (value: false, label: l.songs),
            (value: true, label: l.albums),
          ],
          selected: _albums,
          onSelected: (albums) => setState(() => _albums = albums),
        ),
        const SizedBox(height: 12),
        if ((_albums && albums.isEmpty) || (!_albums && tracks.isEmpty))
          EmptyState(
            title: l.emptyFavorites,
            icon: Icons.favorite_outline_rounded,
          ),
        if (_albums)
          for (final album in albums) AlbumTile(album: album)
        else
          for (final track in tracks)
            TrackTile(
              track: track,
              collection: tracks,
              onMore: () => showTrackActions(context, ref, track),
            ),
      ],
    );
  }
}

class RecentView extends ConsumerStatefulWidget {
  const RecentView({super.key});
  @override
  ConsumerState<RecentView> createState() => _RecentViewState();
}

class _RecentViewState extends ConsumerState<RecentView> {
  bool _albums = false;
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(
      visibleLibraryProvider.select(
        (s) => (
          history: s.history,
          lookup: s.lookup,
          albumHistory: s.albumHistory,
          albums: s.albums,
        ),
      ),
    );
    final l = context.l10n;
    final tracks = state.history
        .map((id) => state.lookup[id])
        .whereType<Track>()
        .toList();
    final albums = [
      for (final id in state.albumHistory)
        if (state.albums[id] case final Album album) album,
    ];
    return ReadingList(
      children: [
        FilterChips(
          options: [
            (value: false, label: l.songs),
            (value: true, label: l.albums),
          ],
          selected: _albums,
          onSelected: (albums) => setState(() => _albums = albums),
        ),
        const SizedBox(height: 12),
        if (_albums ? albums.isEmpty : tracks.isEmpty)
          EmptyState(title: l.emptyRecent, icon: Icons.watch_later_outlined),
        if (_albums) ...[
          for (final album in albums) AlbumTile(album: album),
        ] else ...[
          for (final track in tracks)
            TrackTile(
              track: track,
              collection: tracks,
              onMore: () => showTrackActions(context, ref, track),
            ),
        ],
      ],
    );
  }
}
