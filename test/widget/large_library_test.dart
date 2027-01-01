import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/collections/presentation/playlist_detail_screen.dart';
import 'package:musixflow/features/collections/presentation/select_songs_screen.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/library/presentation/group_detail_screen.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';
import 'package:musixflow/features/playback/presentation/playback_widgets.dart';
import 'package:musixflow/features/playback/presentation/queue_screen.dart';
import 'package:musixflow/shared/widgets/common.dart';

import '../support/interface_harness.dart';

final _tracks = [
  for (var i = 0; i < 2000; i++)
    Track(
      't$i',
      'Song $i',
      'Artist',
      'Album',
      'Genre',
      200,
      0,
      source: Uri.parse('asset:///audio/$i.flac'),
    ),
];

void main() {
  testWidgets('a full playlist opens lazily and explains its limit', (
    tester,
  ) async {
    final container = await mountInterface(tester, tracks: _tracks);
    final library = container.read(libraryProvider.notifier);
    final id = library.createPlaylist('Full');
    final ids = [
      for (var i = 0; i < maxPlaylistTracks; i++) 't${i % _tracks.length}',
    ];
    expect(library.addTracks(id, ids), isTrue);
    openScreen(
      tester.element(find.byType(Scaffold).first),
      PlaylistDetailScreen(id: id),
    );
    await tester.pumpAndSettle();

    final rows = find.byType(TrackTile, skipOffstage: false);
    expect(rows.evaluate().length, inInclusiveRange(1, 40));

    await tapVisible(tester, find.byKey(const ValueKey('add-songs')));
    await tester.tap(find.byKey(const ValueKey('select-t0')));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('confirm-add-songs')));

    expect(find.text('Una lista admite hasta 10.000 canciones.'), findsOne);
    expect(
      container.read(libraryProvider).playlists.single.entries,
      hasLength(maxPlaylistTracks),
    );
  });

  testWidgets('large lists only build the rows near the viewport', (
    tester,
  ) async {
    final container = await mountInterface(tester, tracks: _tracks);
    final library = container.read(libraryProvider.notifier);
    final playlist = library.createPlaylist('Large');
    container.read(playbackProvider.notifier).open(_tracks, _tracks.first);
    await tester.pumpAndSettle();

    for (final (screen, row) in [
      (const QueueScreen(), TrackTile),
      (
        const GroupDetailScreen(name: 'Artist', kind: GroupKind.artist),
        TrackTile,
      ),
      (SelectSongsScreen(playlistId: playlist), CheckboxListTile),
    ]) {
      openScreen(tester.element(find.byType(Scaffold).first), screen);
      await tester.pumpAndSettle();
      final rows = find.descendant(
        of: find.byType(screen.runtimeType),
        matching: find.byType(row, skipOffstage: false),
        skipOffstage: false,
      );
      expect(rows.evaluate().length, inInclusiveRange(1, 40));
      await back(tester);
    }
  });

  testWidgets('queue rows stay aligned when a track left the library', (
    tester,
  ) async {
    final container = await mountInterface(
      tester,
      tracks: _tracks.take(3).toList(),
    );
    const gone = Track('gone', 'Gone', 'Artist', 'Album', 'Genre', 60, 0);
    final playback = container.read(playbackProvider.notifier);
    playback.open([_tracks[0], gone, _tracks[1]], _tracks[0]);
    await tester.pumpAndSettle();
    openScreen(
      tester.element(find.byType(Scaffold).first),
      const QueueScreen(),
    );
    await tester.pumpAndSettle();

    expect(find.byType(UnavailableTrackTile), findsOneWidget);
    await tester.tap(find.byIcon(Icons.remove_circle_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(UnavailableTrackTile), findsNothing);
    expect(container.read(playbackProvider).queue, ['t0', 't1']);
  });
}
