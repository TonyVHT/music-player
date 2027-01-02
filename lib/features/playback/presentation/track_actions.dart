import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/persistence_notice.dart';
import '../../../app/track_sharer_provider.dart';
import '../../../core/music/music_models.dart';
import '../../../core/music/track_sharer.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/input_sheet.dart';
import '../../library/application/library_controller.dart';
import '../application/playback_session_controller.dart';

Future<void> showTrackActions(
  BuildContext context,
  WidgetRef ref,
  Track track,
) async {
  final l = context.l10n;
  final source = track.source;
  final sharer = ref.read(trackSharerProvider);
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
    if (sharer != null && source != null)
      (value: 'share', label: l.share, icon: Icons.share_rounded),
  ]);
  if (!context.mounted || action == null) return;
  final library = ref.read(libraryProvider.notifier);
  final playback = ref.read(playbackProvider.notifier);
  switch (action) {
    case 'favorite':
      library.toggleFavorite(track.id);
    case 'next':
      playback.enqueue(track, next: true);
    case 'queue':
      playback.enqueue(track);
    case 'playlist':
      await choosePlaylist(context, ref, track);
      return;
    case 'share':
      try {
        await sharer!.share(source!);
      } on TrackShareFailure {
        if (context.mounted) notice(context, l.shareFailed);
      }
      return;
  }
  if (context.mounted) noticeComplete(context, ref);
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
  if (added) {
    noticeComplete(context, ref);
  } else {
    notice(context, l.playlistLimit(maxPlaylistTracks));
  }
}
