import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/filter_chips.dart';
import '../../library/application/library_controller.dart';
import '../../library/presentation/group_detail_screen.dart';
import '../../playback/presentation/playback_widgets.dart';
import '../../playback/presentation/track_actions.dart';

class FavoritesView extends ConsumerWidget {
  const FavoritesView({super.key, this.onExplore});
  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(
      visibleLibraryProvider.select(
        (s) => (
          index: s.index,
          favorites: s.favorites,
          favoriteAlbums: s.favoriteAlbums,
        ),
      ),
    );
    final l = context.l10n;
    return _SongAlbumCollection(
      tracks: state.index.inLibraryOrder(state.favorites),
      albums: [
        for (final id in state.favoriteAlbums)
          if (state.index.albums[id] case final Album album) album,
      ],
      emptyTitle: l.emptyFavorites,
      emptySongsBody: l.emptyFavoriteSongsBody,
      emptyAlbumsBody: l.emptyFavoriteAlbumsBody,
      emptyIcon: Icons.favorite_outline_rounded,
      onExplore: onExplore,
    );
  }
}

class RecentView extends ConsumerWidget {
  const RecentView({super.key, this.onExplore});
  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
    return _SongAlbumCollection(
      tracks: [
        for (final id in state.history)
          if (state.lookup[id] case final Track track) track,
      ],
      albums: [
        for (final id in state.albumHistory)
          if (state.albums[id] case final Album album) album,
      ],
      emptyTitle: l.emptyRecent,
      emptySongsBody: l.emptyRecentSongsBody,
      emptyAlbumsBody: l.emptyRecentAlbumsBody,
      emptyIcon: Icons.watch_later_outlined,
      onExplore: onExplore,
    );
  }
}

/// Keeps the song/album filter mounted and aligned while its content changes.
class _SongAlbumCollection extends ConsumerStatefulWidget {
  const _SongAlbumCollection({
    required this.tracks,
    required this.albums,
    required this.emptyTitle,
    required this.emptySongsBody,
    required this.emptyAlbumsBody,
    required this.emptyIcon,
    required this.onExplore,
  });
  final List<Track> tracks;
  final List<Album> albums;
  final String emptyTitle, emptySongsBody, emptyAlbumsBody;
  final IconData emptyIcon;
  final VoidCallback? onExplore;

  @override
  ConsumerState<_SongAlbumCollection> createState() =>
      _SongAlbumCollectionState();
}

class _SongAlbumCollectionState extends ConsumerState<_SongAlbumCollection> {
  bool _albums = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final tracks = widget.tracks;
    final albums = widget.albums;
    final onExplore = widget.onExplore;
    final itemCount = _albums ? albums.length : tracks.length;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: LayoutBuilder(
          builder: (context, constraints) => CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: FilterSegments(
                    options: [
                      (value: false, label: l.songs),
                      (value: true, label: l.albums),
                    ],
                    selected: _albums,
                    onSelected: (albums) => setState(() => _albums = albums),
                  ),
                ),
              ),
              if (itemCount == 0)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Align(
                      alignment: const Alignment(0, -.12),
                      child: EmptyState(
                        title: widget.emptyTitle,
                        body: _albums
                            ? widget.emptyAlbumsBody
                            : widget.emptySongsBody,
                        icon: widget.emptyIcon,
                        action: onExplore == null
                            ? null
                            : OutlinedButton(
                                onPressed: onExplore,
                                child: Text(context.l10n.exploreLibrary),
                              ),
                        horizontal:
                            constraints.maxWidth >= 440 &&
                            constraints.maxHeight < 400 &&
                            MediaQuery.textScalerOf(context).scale(14) <= 21,
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  sliver: SliverList.builder(
                    itemCount: itemCount,
                    itemBuilder: (context, index) => _albums
                        ? AlbumTile(album: albums[index])
                        : TrackTile(
                            track: tracks[index],
                            collection: tracks,
                            onMore: () =>
                                showTrackActions(context, ref, tracks[index]),
                          ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
