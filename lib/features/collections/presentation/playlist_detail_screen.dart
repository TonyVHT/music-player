import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_page.dart';
import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/cover_art.dart';
import '../../../shared/widgets/input_sheet.dart';
import '../../../shared/widgets/reorderable_reading_list.dart';
import '../../library/application/library_controller.dart';
import '../../library/presentation/cover_options.dart';
import '../../playback/presentation/playback_widgets.dart';
import 'select_songs_screen.dart';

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
      (value: 'cover', label: l.changeCover, icon: Icons.image_outlined),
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
    } else if (action == 'cover') {
      final library = ref.read(libraryProvider.notifier);
      await changeCover(
        context,
        ref,
        current: playlist.cover,
        onChanged: (cover) => library.setPlaylistCover(id, cover),
      );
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
      hasHeading: true,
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
              track: tracks.firstOrNull,
              cover: playlist.cover,
              size: 160,
            ),
          ),
          SectionTitle.centered(
            playlist.name,
            subtitle: l.songCount(tracks.length),
          ),
          Wrap(
            alignment: WrapAlignment.center,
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
        itemCount: playlist.entries.length,
        itemBuilder: (context, index) {
          final entry = playlist.entries[index];
          final track = state.lookup[entry.trackId];
          final controller = ref.read(libraryProvider.notifier);
          if (track == null) {
            return UnavailableTrackTile(
              key: ValueKey(entry.id),
              removeLabel: l.removePlaylistTrack,
              onRemove: () => controller.removePlaylistTrack(id, index),
            );
          }
          void showActions() =>
              _trackActions(context, ref, playlist, index, track);
          return TrackTile(
            key: ValueKey(entry.id),
            track: track,
            onTap: () => playTrack(
              context,
              ref,
              tracks,
              track,
              selectedIndex: playableIndices[index],
            ),
            onMore: showActions,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l.more,
                  icon: const Icon(Icons.more_horiz_rounded),
                  onPressed: showActions,
                ),
                TrackDragHandle(
                  key: ValueKey('playlist-drag-${entry.id}'),
                  index: index,
                  title: track.title,
                  onMoveUp: index == 0
                      ? null
                      : () =>
                            controller.movePlaylistTrack(id, index, index - 1),
                  onMoveDown: index == playlist.entries.length - 1
                      ? null
                      : () =>
                            controller.movePlaylistTrack(id, index, index + 1),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
