import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/preferences.dart';
import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/cover_art.dart';
import '../../../shared/widgets/cover_tile.dart';
import '../../../shared/widgets/filter_chips.dart';
import '../../../shared/widgets/input_sheet.dart';
import '../../../shared/widgets/search_field.dart';
import '../../playback/presentation/playback_widgets.dart';
import '../../playback/presentation/track_actions.dart';
import '../application/library_controller.dart';
import '../application/library_query.dart';
import '../application/track_search.dart';
import 'group_detail_screen.dart';
import 'import_screen.dart';
import 'library_header.dart';
import 'track_grid_tile.dart';

class LibraryView extends ConsumerStatefulWidget {
  const LibraryView({super.key});
  @override
  ConsumerState<LibraryView> createState() => _LibraryViewState();
}

class _LibraryViewState extends ConsumerState<LibraryView> {
  LibraryCategory _category = LibraryCategory.songs;
  LibrarySort _sort = LibrarySort.title;
  final _query = TextEditingController();
  final _search = TrackSearch();
  ({List<Track> tracks, GroupKind kind, LibrarySort sort, bool isGrid})?
  _groupedBy;
  Widget? _groupsSliver;

  @override
  void initState() {
    super.initState();
    _query.addListener(_changed);
    _search.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _query.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _chooseSort() async {
    final l = context.l10n;
    final sort = await chooseOption(context, l.sort, [
      (
        value: LibrarySort.title,
        label: l.sortTitle,
        icon: Icons.sort_by_alpha_rounded,
      ),
      (
        value: LibrarySort.artist,
        label: l.sortArtist,
        icon: Icons.person_outline_rounded,
      ),
      (
        value: LibrarySort.recentlyAdded,
        label: l.sortAdded,
        icon: Icons.schedule_rounded,
      ),
    ]);
    if (mounted && sort != null) setState(() => _sort = sort);
  }

  @override
  Widget build(BuildContext context) {
    final layout = ref.watch(
      preferencesProvider.select((p) => p.libraryLayout),
    );
    final l = context.l10n;
    final index = ref.watch(visibleLibraryProvider.select((s) => s.index));
    if (index.tracks.isEmpty) {
      return EmptyStatePage(
        key: const ValueKey('library-empty'),
        title: l.emptyLibrary,
        body: l.emptyLibraryBody,
        icon: Icons.library_music_outlined,
        action: FilledButton.icon(
          onPressed: () => openImport(context),
          icon: const Icon(Icons.add_rounded),
          label: Text(l.importMusic),
        ),
      );
    }
    _search.update(index.sortedBy(_sort), _query.text);
    final tracks = _search.results;
    final group = _category.group;
    final header = <Widget>[
      SearchField(
        key: const ValueKey('search-input'),
        controller: _query,
        hint: l.searchHint,
      ),
      const SizedBox(height: 16),
      LibraryToolbar(songCount: tracks.length, onSort: _chooseSort),
      const SizedBox(height: 4),
      FilterChips(
        options: [
          (value: LibraryCategory.songs, label: l.songs),
          (value: LibraryCategory.albums, label: l.albums),
          (value: LibraryCategory.artists, label: l.artists),
          (value: LibraryCategory.genres, label: l.genres),
        ],
        selected: _category,
        onSelected: (category) => setState(() => _category = category),
      ),
      const SizedBox(height: 16),
    ];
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
            if (tracks.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverToBoxAdapter(
                  child: EmptyState(
                    title: l.noResults,
                    icon: Icons.search_off_rounded,
                  ),
                ),
              )
            else if (group != null)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: _groups(tracks, group, layout == LibraryLayout.grid),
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
                sliver: SliverCoverGrid(
                  itemCount: tracks.length,
                  itemBuilder: (context, index) => TrackGridTile(
                    track: tracks[index],
                    onPlay: () =>
                        playTrack(context, ref, tracks, tracks[index]),
                    onMore: () => showTrackActions(context, ref, tracks[index]),
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  /// Grouping walks every match, so it is redone only when its inputs change.
  Widget _groups(List<Track> tracks, GroupKind kind, bool isGrid) {
    final inputs = (tracks: tracks, kind: kind, sort: _sort, isGrid: isGrid);
    final cached = _groupsSliver;
    if (cached != null && inputs == _groupedBy) return cached;
    _groupedBy = inputs;
    return _groupsSliver = switch (kind) {
      GroupKind.album => _albums(tracks, isGrid),
      GroupKind.artist => _namedGroups(
        tracks,
        kind,
        (track) => track.artist,
        isGrid,
      ),
      GroupKind.genre => _namedGroups(
        tracks,
        kind,
        (track) => track.genre,
        isGrid,
      ),
    };
  }

  Widget _albums(List<Track> tracks, bool isGrid) {
    final groups = groupAlbums(tracks).values;
    final albums = _sort == LibrarySort.title
        ? sortedByName(groups, (album) => album.name)
        : groups.toList();
    if (isGrid) {
      return SliverCoverGrid(
        itemCount: albums.length,
        itemBuilder: (context, index) => AlbumGridTile(album: albums[index]),
      );
    }
    return SliverList.builder(
      itemCount: albums.length,
      itemBuilder: (context, index) => AlbumTile(album: albums[index]),
    );
  }

  Widget _namedGroups(
    List<Track> tracks,
    GroupKind kind,
    String Function(Track) nameOf,
    bool isGrid,
  ) {
    final groups = <String, ({Track first, int count})>{};
    for (final track in tracks) {
      groups.update(
        nameOf(track),
        (group) => (first: group.first, count: group.count + 1),
        ifAbsent: () => (first: track, count: 1),
      );
    }
    final names = _sort == LibrarySort.title
        ? sortedByName(groups.keys, (name) => name)
        : groups.keys.toList();
    Widget cover(String name, double size) => kind == GroupKind.genre
        ? CoverArt.genre(name, size: size)
        : CoverArt.artist(track: groups[name]!.first, size: size);
    void open(String name) =>
        openScreen(context, GroupDetailScreen(name: name, kind: kind));
    if (isGrid) {
      return SliverCoverGrid(
        itemCount: names.length,
        itemBuilder: (context, index) {
          final name = names[index];
          return CoverTile(
            cover: (size) => cover(name, size),
            title: kind.label(context.l10n, name),
            subtitle: context.l10n.songCount(groups[name]!.count),
            isCentered: kind == GroupKind.artist,
            onTap: () => open(name),
          );
        },
      );
    }
    return SliverList.builder(
      itemCount: names.length,
      itemBuilder: (context, index) {
        final name = names[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 4),
          leading: cover(name, 48),
          title: Text(kind.label(context.l10n, name)),
          subtitle: Text(context.l10n.songCount(groups[name]!.count)),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => open(name),
        );
      },
    );
  }
}
