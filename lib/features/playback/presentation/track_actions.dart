import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/input_sheet.dart';
import '../../library/application/library_controller.dart';
import '../application/playback_session_controller.dart';

Future<void> showTrackActions(
  BuildContext context,
  WidgetRef ref,
  Track track, {
  VoidCallback? onEqualizer,
}) async {
  final l = context.l10n;
  final favorite = ref.read(libraryProvider).favorites.contains(track.id);
  final action = await chooseOption(context, track.title, [
    (
      value: 'favorite',
      label: favorite ? l.removeFavorite : l.addFavorite,
      icon: favorite ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
    ),
    (value: 'next', label: l.playNext, icon: Icons.playlist_play_rounded),
    (value: 'queue', label: l.addQueue, icon: Icons.queue_music_rounded),
    (value: 'playlist', label: l.addPlaylist, icon: Icons.playlist_add_rounded),
    if (onEqualizer != null)
      (value: 'equalizer', label: l.equalizer, icon: Icons.graphic_eq_rounded),
  ]);
  if (!context.mounted || action == null) return;
  final library = ref.read(libraryProvider.notifier);
  final playback = ref.read(playbackProvider.notifier);
  switch (action) {
    case 'equalizer':
      onEqualizer?.call();
      return;
    case 'favorite':
      library.toggleFavorite(track.id);
    case 'next':
      playback.enqueue(track, next: true);
    case 'queue':
      playback.enqueue(track);
    case 'playlist':
      await choosePlaylist(context, ref, track);
      return;
  }
  if (context.mounted) notice(context, l.operationComplete);
}

Future<void> choosePlaylist(
  BuildContext context,
  WidgetRef ref,
  Track track,
) async {
  final l = context.l10n;
  final playlists = ref.read(libraryProvider).playlists;
  var id = await chooseOption(context, l.addPlaylist, [
    for (final playlist in playlists)
      (
        value: playlist.id,
        label: playlist.name,
        icon: Icons.queue_music_rounded,
      ),
    (value: '__new', label: l.createPlaylist, icon: Icons.add_rounded),
  ]);
  if (!context.mounted || id == null) return;
  if (id == '__new') {
    final name = await askName(
      context,
      title: l.createPlaylist,
      existingNames: playlists.map((p) => p.name),
    );
    if (!context.mounted || name == null) return;
    id = ref.read(libraryProvider.notifier).createPlaylist(name);
  }
  final added = ref.read(libraryProvider.notifier).addTracks(id, [track.id]);
  notice(
    context,
    added ? l.operationComplete : l.playlistLimit(maxPlaylistTracks),
  );
}
