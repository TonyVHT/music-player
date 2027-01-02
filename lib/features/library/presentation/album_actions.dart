import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/input_sheet.dart';
import '../../playback/presentation/playback_widgets.dart';
import '../application/library_controller.dart';
import 'cover_options.dart';

Future<void> showAlbumActions(
  BuildContext context,
  WidgetRef ref,
  Album album,
) async {
  final l = context.l10n;
  final isFavorite = ref
      .read(libraryProvider)
      .favoriteAlbums
      .contains(album.id);
  final action = await chooseOption(context, l.albumLabel(album.name), [
    (value: 'play', label: l.play, icon: Icons.play_arrow_rounded),
    (
      value: 'favorite',
      label: isFavorite ? l.removeFavorite : l.addFavorite,
      icon: isFavorite
          ? Icons.favorite_rounded
          : Icons.favorite_outline_rounded,
    ),
    (value: 'cover', label: l.changeCover, icon: Icons.image_outlined),
  ]);
  if (!context.mounted) return;
  switch (action) {
    case 'play':
      playTrack(context, ref, album.tracks, album.tracks.first);
    case 'favorite':
      ref.read(libraryProvider.notifier).toggleAlbumFavorite(album.id);
    case 'cover':
      await changeAlbumCover(context, ref, album.id);
  }
}

Future<void> changeAlbumCover(BuildContext context, WidgetRef ref, AlbumId id) {
  final library = ref.read(libraryProvider.notifier);
  return changeCover(
    context,
    ref,
    current: ref.read(libraryProvider).albumCovers[id],
    onChanged: (cover) => library.setAlbumCover(id, cover),
  );
}
