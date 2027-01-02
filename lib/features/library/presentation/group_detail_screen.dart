import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_page.dart';
import '../../../app/theme.dart';
import '../../../core/music/music_models.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/cover_art.dart';
import '../../../shared/widgets/cover_tile.dart';
import '../../playback/presentation/playback_widgets.dart';
import '../../playback/presentation/track_actions.dart';
import '../application/library_controller.dart';
import '../application/library_query.dart';
import 'album_actions.dart';
import 'cover_options.dart';

export '../application/library_query.dart' show GroupKind;

extension GroupLabel on GroupKind {
  String label(AppLocalizations l10n, String name) => switch (this) {
    GroupKind.album => l10n.albumLabel(name),
    GroupKind.artist => l10n.artistLabel(name),
    GroupKind.genre => l10n.genreLabel(name),
  };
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
        (s) => (index: s.index, favoriteAlbums: s.favoriteAlbums),
      ),
    );
    final tracks =
        switch (kind) {
          GroupKind.album => state.index.albums[albumId]?.tracks,
          GroupKind.artist => state.index.artists[name],
          GroupKind.genre => state.index.genres[name],
        } ??
        const <Track>[];
    final label = kind.label(context.l10n, name);
    final favorite = state.favoriteAlbums.contains(albumId);
    return SessionPage(
      title: label,
      hasHeading: tracks.isNotEmpty,
      actions: [
        if (kind == GroupKind.album && tracks.isNotEmpty) ...[
          IconButton(
            key: const ValueKey('change-cover'),
            tooltip: context.l10n.changeCover,
            icon: const Icon(Icons.image_outlined),
            onPressed: () => changeAlbumCover(context, ref, albumId!),
          ),
          IconButton(
            tooltip: favorite
                ? context.l10n.removeFavorite
                : context.l10n.addFavorite,
            icon: Icon(
              favorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_outline_rounded,
              color: favorite ? Theme.of(context).colorScheme.favorite : null,
            ),
            onPressed: () => ref
                .read(libraryProvider.notifier)
                .toggleAlbumFavorite(albumId!),
          ),
        ],
      ],
      child: ReadingList.builder(
        header: [
          if (tracks.isNotEmpty)
            Center(
              child: switch (kind) {
                GroupKind.album => EditableCover(
                  cover: CoverArt(track: tracks.first, size: 180),
                  onTap: () => changeAlbumCover(context, ref, albumId!),
                ),
                GroupKind.artist => CoverArt.artist(
                  track: tracks.first,
                  size: 180,
                ),
                GroupKind.genre => CoverArt.genre(name, size: 180),
              },
            ),
          SectionTitle.centered(
            label,
            subtitle: context.l10n.songCount(tracks.length),
          ),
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
              AlbumTile(album: state.index.albums[id]!),
          ],
          SectionTitle(context.l10n.songs),
        ],
        itemCount: tracks.length,
        itemBuilder: (context, index) => TrackTile(
          track: tracks[index],
          collection: tracks,
          onMore: () => showTrackActions(context, ref, tracks[index]),
        ),
      ),
    );
  }
}

class AlbumTile extends ConsumerWidget {
  const AlbumTile({super.key, required this.album});
  final Album album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artist = context.l10n.artistLabel(album.artist);
    return ListTile(
      key: ValueKey(album.id),
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: CoverArt(track: album.tracks.first, size: 48),
      title: Text(context.l10n.albumLabel(album.name)),
      subtitle: Text(
        '$artist · ${context.l10n.songCount(album.tracks.length)}',
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onLongPress: () => showAlbumActions(context, ref, album),
      onTap: () => _openAlbum(context, album),
    );
  }
}

class AlbumGridTile extends ConsumerWidget {
  const AlbumGridTile({super.key, required this.album});
  final Album album;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CoverTile(
    key: ValueKey(album.id),
    cover: (size) => CoverArt(track: album.tracks.first, size: size),
    title: context.l10n.albumLabel(album.name),
    subtitle: context.l10n.artistLabel(album.artist),
    onTap: () => _openAlbum(context, album),
    onMore: () => showAlbumActions(context, ref, album),
  );
}

void _openAlbum(BuildContext context, Album album) => openScreen(
  context,
  GroupDetailScreen(name: album.name, kind: GroupKind.album, albumId: album.id),
);
