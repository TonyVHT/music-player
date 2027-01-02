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
import 'playlists_view.dart';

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
          playlists: s.playlists,
        ),
      ),
    );
    final l = context.l10n;
    return _FilteredCollection(
      tracks: state.index.inLibraryOrder(state.favorites),
      collectionsLabel: l.playlistsAndAlbums,
      collections: [
        for (final playlist in state.playlists)
          if (playlist.isFavorite)
            PlaylistTile(
              playlist: playlist,
              firstTrack: state.index.lookup[playlist.trackIds.firstOrNull],
              compact: true,
            ),
        for (final id in state.favoriteAlbums)
          if (state.index.albums[id] case final Album album)
            AlbumTile(album: album),
      ],
      emptyTitle: l.emptyFavorites,
      emptySongsBody: l.emptyFavoriteSongsBody,
      emptyCollectionsBody: l.emptyFavoriteCollectionsBody,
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
    return _FilteredCollection(
      tracks: [
        for (final id in state.history)
          if (state.lookup[id] case final Track track) track,
      ],
      collectionsLabel: l.albums,
      collections: [
        for (final id in state.albumHistory)
          if (state.albums[id] case final Album album) AlbumTile(album: album),
      ],
      emptyTitle: l.emptyRecent,
      emptySongsBody: l.emptyRecentSongsBody,
      emptyCollectionsBody: l.emptyRecentAlbumsBody,
      emptyIcon: Icons.watch_later_outlined,
      onExplore: onExplore,
    );
  }
}

/// Keeps the filter mounted and aligned while its content changes.
class _FilteredCollection extends ConsumerStatefulWidget {
  const _FilteredCollection({
    required this.tracks,
    required this.collectionsLabel,
    required this.collections,
    required this.emptyTitle,
    required this.emptySongsBody,
    required this.emptyCollectionsBody,
    required this.emptyIcon,
    required this.onExplore,
  });
  final List<Track> tracks;
  final String collectionsLabel;
  final List<Widget> collections;
  final String emptyTitle, emptySongsBody, emptyCollectionsBody;
  final IconData emptyIcon;
  final VoidCallback? onExplore;

  @override
  ConsumerState<_FilteredCollection> createState() =>
      _FilteredCollectionState();
}

class _FilteredCollectionState extends ConsumerState<_FilteredCollection> {
  bool _showsCollections = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final tracks = widget.tracks;
    final collections = widget.collections;
    final onExplore = widget.onExplore;
    final itemCount = _showsCollections ? collections.length : tracks.length;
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
                      (value: true, label: widget.collectionsLabel),
                    ],
                    selected: _showsCollections,
                    onSelected: (value) =>
                        setState(() => _showsCollections = value),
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
                        body: _showsCollections
                            ? widget.emptyCollectionsBody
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
                    itemBuilder: (context, index) => _showsCollections
                        ? collections[index]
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
