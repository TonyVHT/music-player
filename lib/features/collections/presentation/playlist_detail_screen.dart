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
import 'playlist_actions.dart';
import 'select_songs_screen.dart';

class PlaylistDetailScreen extends ConsumerWidget {
  const PlaylistDetailScreen({super.key, required this.id});
  final String id;

  Future<void> _actions(
    BuildContext context,
    WidgetRef ref,
    Playlist playlist,
  ) async {
    final isDeleted = await showPlaylistActions(context, ref, playlist);
    if (isDeleted && context.mounted) Navigator.of(context).pop();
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
            child: EditableCover(
              cover: CoverArt(
                track: tracks.firstOrNull,
                cover: playlist.cover,
                size: 160,
              ),
              onTap: () => changePlaylistCover(context, ref, playlist),
            ),
          ),
          SectionTitle.centered(
            playlist.name,
            subtitle: l.songCount(tracks.length),
            onTap: () => renamePlaylist(context, ref, playlist),
            tapHint: l.rename,
          ),
          _EqualButtons(
            first: FilledButton.icon(
              style: _EqualButtons.style,
              onPressed: tracks.isEmpty
                  ? null
                  : () => playTrack(context, ref, tracks, tracks.first),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l.play),
            ),
            second: OutlinedButton.icon(
              key: const ValueKey('add-songs'),
              style: _EqualButtons.style,
              onPressed: () =>
                  openScreen(context, SelectSongsScreen(playlistId: id)),
              icon: const Icon(Icons.add_rounded),
              label: Text(l.add, semanticsLabel: l.addSongs),
            ),
          ),
          const SizedBox(height: 8),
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

/// Shares the width of the page, or stacks the buttons if their text would not
/// fit.
class _EqualButtons extends StatelessWidget {
  const _EqualButtons({required this.first, required this.second});
  final Widget first, second;

  static const style = ButtonStyle(
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      return constraints.maxWidth / scale < 240
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [first, second],
            )
          : Row(
              spacing: 12,
              children: [
                Expanded(child: first),
                Expanded(child: second),
              ],
            );
    },
  );
}
