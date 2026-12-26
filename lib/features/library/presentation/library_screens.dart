import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/navigation.dart';
import '../../../app/preferences.dart';
import '../../../app/session_page.dart';
import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/input_sheet.dart';
import '../../library/application/library_controller.dart';
import '../../playback/application/playback_session_controller.dart';
import '../../playback/presentation/playback_widgets.dart';
import '../../playback/presentation/track_actions.dart';
import '../application/library_query.dart';

export '../application/library_query.dart' show GroupKind;

class LibraryView extends ConsumerStatefulWidget {
  const LibraryView({super.key});
  @override
  ConsumerState<LibraryView> createState() => _LibraryViewState();
}

class _LibraryViewState extends ConsumerState<LibraryView> {
  LibraryCategory _category = LibraryCategory.songs;
  LibrarySort _sort = LibrarySort.title;
  final _query = TextEditingController();
  List<Track>? _source;
  List<Track> _matches = const [];
  String _matchedQuery = '';
  LibrarySort? _matchedSort;

  List<Track> _matchingTracks(List<Track> source, String query) {
    if (identical(source, _source) &&
        query == _matchedQuery &&
        _sort == _matchedSort) {
      return _matches;
    }
    final tracks = matchingLibraryTracks(source, query, _sort);
    _source = source;
    _matchedQuery = query;
    _matchedSort = _sort;
    return _matches = tracks;
  }

  @override
  void initState() {
    super.initState();
    _query.addListener(_queryChanged);
  }

  void _queryChanged() => setState(() {});

  @override
  void dispose() {
    _query.removeListener(_queryChanged);
    _query.dispose();
    super.dispose();
  }

  Future<void> _chooseSort() async {
    final l = context.l10n;
    final sort = await chooseOption(context, l.sort, [
      (value: LibrarySort.title, label: l.sortTitle, icon: Icons.sort_by_alpha),
      (
        value: LibrarySort.artist,
        label: l.sortArtist,
        icon: Icons.person_outline,
      ),
      (
        value: LibrarySort.recentlyAdded,
        label: l.sortAdded,
        icon: Icons.schedule,
      ),
    ]);
    if (mounted && sort != null) setState(() => _sort = sort);
  }

  @override
  Widget build(BuildContext context) {
    final recent = ref.watch(
      visibleLibraryProvider.select((s) => s.lastPlayed),
    );
    final layout = ref.watch(
      preferencesProvider.select((p) => p.libraryLayout),
    );
    final l = context.l10n;
    final query = searchable(_query.text);
    final tracks = _matchingTracks(ref.watch(visibleTracksProvider), query);
    final group = _category.group;
    final last = ref.watch(visibleTracksProvider).isEmpty ? null : recent;
    final header = <Widget>[
      if (last == null)
        Card(
          key: const ValueKey('library-welcome'),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SectionTitle(l.welcomeTitle, subtitle: l.welcomeMessage),
          ),
        )
      else
        Card(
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
                      CoverArt(art: last.art, size: 96),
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
                              last.title,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(last.artist),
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
                subtitle: Text(last.album),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => openScreen(
                  context,
                  GroupDetailScreen(
                    name: last.album,
                    kind: GroupKind.album,
                    albumId: last.albumId,
                  ),
                ),
              ),
            ],
          ),
        ),
      LibrarySearchBar(
        controller: _query,
        onAdd: () => openScreen(context, const ImportScreen()),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: Text(
              l.songCount(tracks.length),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          IconButton(
            key: const ValueKey('toggle-library-layout'),
            tooltip: layout == LibraryLayout.list ? l.gridView : l.listView,
            onPressed: () => ref
                .read(preferencesProvider.notifier)
                .libraryLayout(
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
            onPressed: _chooseSort,
            icon: const Icon(Icons.sort_rounded),
          ),
        ],
      ),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final category in LibraryCategory.values)
            ChoiceChip(
              label: Text(switch (category) {
                LibraryCategory.songs => l.songs,
                LibraryCategory.albums => l.albums,
                LibraryCategory.artists => l.artists,
                LibraryCategory.genres => l.genres,
              }),
              selected: category == _category,
              onSelected: (_) => setState(() => _category = category),
            ),
        ],
      ),
      const SizedBox(height: 16),
    ];
    final empty = ref.watch(visibleTracksProvider).isEmpty;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: CustomScrollView(
          key: const PageStorageKey('library-scroll'),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              sliver: SliverList.list(children: header),
            ),
            if (empty || tracks.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverToBoxAdapter(
                  child: empty
                      ? EmptyState(
                          title: l.emptyLibrary,
                          body: l.emptyLibraryBody,
                          action: FilledButton(
                            onPressed: () =>
                                openScreen(context, const ImportScreen()),
                            child: Text(l.importMusic),
                          ),
                        )
                      : EmptyState(
                          title: l.noResults,
                          icon: Icons.search_off_rounded,
                        ),
                ),
              )
            else if (group != null)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList.list(
                  children: _groups(context, tracks, group),
                ),
              )
            else if (layout == LibraryLayout.list)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList.builder(
                  itemCount: tracks.length,
                  itemBuilder: (context, index) {
                    final track = tracks[index];
                    return TrackTile(
                      key: ValueKey('library-track-${track.id}'),
                      track: track,
                      collection: tracks,
                      onMore: () => showTrackActions(context, ref, track),
                    );
                  },
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverLayoutBuilder(
                  builder: (context, constraints) {
                    final scale =
                        MediaQuery.textScalerOf(context).scale(16) / 16;
                    final minTile = 140 * scale;
                    final columns =
                        ((constraints.crossAxisExtent + 12) / (minTile + 12))
                            .floor()
                            .clamp(1, 5);
                    return SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                      ),
                      itemCount: tracks.length,
                      itemBuilder: (context, index) => TrackGridTile(
                        track: tracks[index],
                        onPlay: () =>
                            playTrack(context, ref, tracks, tracks[index]),
                        onMore: () =>
                            showTrackActions(context, ref, tracks[index]),
                      ),
                    );
                  },
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  List<Widget> _groups(
    BuildContext context,
    List<Track> tracks,
    GroupKind group,
  ) => switch (group) {
    GroupKind.album => _albums(tracks),
    GroupKind.artist => _namedGroups(
      context,
      tracks,
      GroupKind.artist,
      (track) => track.artist,
    ),
    GroupKind.genre => _namedGroups(
      context,
      tracks,
      GroupKind.genre,
      (track) => track.genre,
    ),
  };

  List<Widget> _albums(List<Track> tracks) {
    final albums = groupAlbums(tracks).values.toList();
    if (_sort == LibrarySort.title) {
      albums.sort((a, b) => searchable(a.name).compareTo(searchable(b.name)));
    }
    return [for (final album in albums) Card(child: AlbumTile(album: album))];
  }

  List<Widget> _namedGroups(
    BuildContext context,
    List<Track> tracks,
    GroupKind kind,
    String Function(Track) nameOf,
  ) {
    final names = tracks.map(nameOf).toSet().toList();
    if (_sort == LibrarySort.title) {
      names.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    }
    return [
      for (final name in names)
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: CoverArt(
              art: tracks.firstWhere((track) => nameOf(track) == name).art,
              size: 52,
            ),
            title: Text(name),
            subtitle: Text(
              context.l10n.songCount(
                tracks.where((track) => nameOf(track) == name).length,
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                openScreen(context, GroupDetailScreen(name: name, kind: kind)),
          ),
        ),
    ];
  }
}

class LibrarySearchBar extends StatelessWidget {
  const LibrarySearchBar({
    super.key,
    required this.controller,
    required this.onAdd,
  });
  final TextEditingController controller;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: colors.tertiary.withValues(alpha: .03),
              border: Border.all(color: colors.tertiary.withValues(alpha: .22)),
            ),
            child: TextField(
              key: const ValueKey('search-input'),
              controller: controller,
              textInputAction: TextInputAction.search,
              inputFormatters: [LengthLimitingTextInputFormatter(200)],
              onSubmitted: (_) => FocusScope.of(context).unfocus(),
              decoration: InputDecoration(
                labelText: context.l10n.searchHint,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: colors.primary, width: 2),
                ),
                prefixIcon: Icon(Icons.search_rounded, color: colors.tertiary),
                suffixIcon: controller.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: context.l10n.clearSearch,
                        onPressed: controller.clear,
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          key: const ValueKey('library-add'),
          tooltip: context.l10n.importMusic,
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}

class TrackGridTile extends StatelessWidget {
  const TrackGridTile({
    super.key,
    required this.track,
    required this.onPlay,
    required this.onMore,
  });
  final Track track;
  final VoidCallback onPlay, onMore;

  @override
  Widget build(BuildContext context) => Material(
    key: ValueKey('grid-track-${track.id}'),
    clipBehavior: Clip.antiAlias,
    borderRadius: BorderRadius.circular(20),
    color: Theme.of(context).colorScheme.surfaceContainer,
    child: Stack(
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (context, constraints) =>
              CoverArt(art: track.art, size: constraints.maxWidth),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: .9),
                ],
              ),
            ),
          ),
        ),
        InkWell(
          onTap: onPlay,
          onLongPress: onMore,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 48, 12, 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  track.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  track.artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: IconButton(
            tooltip: context.l10n.more,
            style: IconButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.black.withValues(alpha: .45),
            ),
            onPressed: onMore,
            icon: const Icon(Icons.more_horiz),
          ),
        ),
      ],
    ),
  );
}

class GroupDetailScreen extends ConsumerWidget {
  const GroupDetailScreen({
    super.key,
    required this.name,
    required this.kind,
    this.albumId,
  }) : assert(kind != GroupKind.album || albumId != null);
  final String name;
  final GroupKind kind;
  final AlbumId? albumId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(
      visibleLibraryProvider.select(
        (s) => (
          tracks: s.tracks,
          favoriteAlbums: s.favoriteAlbums,
          albums: s.albums,
        ),
      ),
    );
    final tracks = state.tracks
        .where(
          (t) => switch (kind) {
            GroupKind.album => t.albumId == albumId,
            GroupKind.artist => t.artist == name,
            GroupKind.genre => t.genre == name,
          },
        )
        .toList();
    final favorite = state.favoriteAlbums.contains(albumId);
    return SessionPage(
      title: name,
      actions: [
        if (kind == GroupKind.album)
          IconButton(
            tooltip: favorite
                ? context.l10n.removeFavorite
                : context.l10n.addFavorite,
            icon: Icon(
              favorite ? Icons.favorite : Icons.favorite_outline,
              color: favorite ? Colors.redAccent : null,
            ),
            onPressed: () => ref
                .read(libraryProvider.notifier)
                .toggleAlbumFavorite(albumId!),
          ),
      ],
      child: ReadingList(
        children: [
          if (tracks.isNotEmpty)
            Center(child: CoverArt(art: tracks.first.art, size: 180)),
          SectionTitle(name, subtitle: context.l10n.songCount(tracks.length)),
          FilledButton.icon(
            onPressed: tracks.isEmpty
                ? null
                : () {
                    playTrack(context, ref, tracks, tracks.first);
                  },
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(context.l10n.play),
          ),
          if (kind == GroupKind.artist) ...[
            SectionTitle(context.l10n.albums),
            for (final id in tracks.map((t) => t.albumId).toSet())
              AlbumTile(album: state.albums[id]!),
          ],
          SectionTitle(context.l10n.songs),
          for (final track in tracks)
            TrackTile(
              track: track,
              collection: tracks,
              onMore: () => showTrackActions(context, ref, track),
            ),
        ],
      ),
    );
  }
}

class AlbumTile extends StatelessWidget {
  const AlbumTile({super.key, required this.album});
  final Album album;

  @override
  Widget build(BuildContext context) {
    final name = album.name.trim().isEmpty
        ? context.l10n.unknownAlbum
        : album.name;
    final artist = album.artist.trim().isEmpty
        ? context.l10n.unknownArtist
        : album.artist;
    return ListTile(
      key: ValueKey(album.id),
      leading: CoverArt(art: album.art, size: 48),
      title: Text(name),
      subtitle: Text(
        '$artist · ${context.l10n.songCount(album.tracks.length)}',
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => openScreen(
        context,
        GroupDetailScreen(name: name, kind: GroupKind.album, albumId: album.id),
      ),
    );
  }
}

class ImportScreen extends StatelessWidget {
  const ImportScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    return SessionPage(
      title: l.importMusic,
      child: ReadingList(
        children: [
          SectionTitle(ios ? l.importIos : l.scanAndroid),
          const SizedBox(height: 24),
          const Icon(Icons.library_add_outlined, size: 80),
          const SizedBox(height: 24),
          Text(l.libraryIntegrationPending),
        ],
      ),
    );
  }
}
