import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/input_sheet.dart';
import '../../library/application/library_controller.dart';
import '../../library/presentation/cover_options.dart';

/// Returns whether the playlist was deleted.
Future<bool> showPlaylistActions(
  BuildContext context,
  WidgetRef ref,
  Playlist playlist,
) async {
  final l = context.l10n;
  final action = await chooseOption(context, playlist.name, [
    (
      value: 'favorite',
      label: playlist.isFavorite ? l.removeFavorite : l.addFavorite,
      icon: playlist.isFavorite
          ? Icons.favorite_rounded
          : Icons.favorite_outline_rounded,
    ),
    (value: 'rename', label: l.rename, icon: Icons.edit_outlined),
    (value: 'cover', label: l.changeCover, icon: Icons.image_outlined),
    (value: 'delete', label: l.delete, icon: Icons.delete_outline_rounded),
  ]);
  if (!context.mounted) return false;
  switch (action) {
    case 'favorite':
      ref.read(libraryProvider.notifier).togglePlaylistFavorite(playlist.id);
    case 'rename':
      await renamePlaylist(context, ref, playlist);
    case 'cover':
      await changePlaylistCover(context, ref, playlist);
    case 'delete':
      final confirmed = await confirmAction(
        context,
        l.delete,
        l.deletePlaylistBody,
      );
      if (!context.mounted || !confirmed) return false;
      ref.read(libraryProvider.notifier).deletePlaylist(playlist.id);
      return true;
  }
  return false;
}

Future<void> renamePlaylist(
  BuildContext context,
  WidgetRef ref,
  Playlist playlist,
) async {
  final name = await askName(
    context,
    title: context.l10n.rename,
    initialValue: playlist.name,
    existingNames: ref
        .read(libraryProvider)
        .playlists
        .where((p) => p.id != playlist.id)
        .map((p) => p.name),
  );
  if (!context.mounted || name == null) return;
  ref.read(libraryProvider.notifier).renamePlaylist(playlist.id, name);
}

Future<void> changePlaylistCover(
  BuildContext context,
  WidgetRef ref,
  Playlist playlist,
) {
  final library = ref.read(libraryProvider.notifier);
  return changeCover(
    context,
    ref,
    current: playlist.cover,
    onChanged: (cover) => library.setPlaylistCover(playlist.id, cover),
  );
}
