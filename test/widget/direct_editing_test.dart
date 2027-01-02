import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/features/collections/presentation/playlist_detail_screen.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/library/presentation/group_detail_screen.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';
import 'package:musixflow/features/playback/presentation/playback_widgets.dart';
import 'package:musixflow/features/playback/presentation/player_screen.dart';
import 'package:musixflow/l10n/generated/app_localizations.dart';
import 'package:musixflow/shared/widgets/common.dart';
import 'package:musixflow/shared/widgets/cover_art.dart';

import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

final _l = lookupAppLocalizations(const Locale('es'));

void main() {
  Finder key(String value) => find.byKey(ValueKey(value));
  final album = sampleTracks.first.albumId;

  Future<void> hold(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.longPress(target);
    await tester.pumpAndSettle();
  }

  testWidgets('tapping the cover of an album changes it', (tester) async {
    final container = await mountInterface(tester);
    await tapVisible(tester, find.text(_l.albums));
    await tapVisible(tester, find.byKey(ValueKey(album)));
    await tapVisible(tester, key('tap-cover'));
    await tapVisible(tester, find.text(_l.chooseCoverDesign));
    await tapVisible(tester, key('save-cover'));
    expect(container.read(libraryProvider).albumCovers.keys, [album]);
  });

  testWidgets('holding an album plays it, marks it, or changes its cover', (
    tester,
  ) async {
    final container = await mountInterface(tester);
    await tapVisible(tester, find.text(_l.albums));
    final tile = find.byKey(ValueKey(album));

    await hold(tester, tile);
    await tapVisible(tester, key('option-favorite'));
    expect(container.read(libraryProvider).favoriteAlbums, {album});

    await hold(tester, tile);
    expect(find.text(_l.removeFavorite), findsOneWidget);
    await tapVisible(tester, key('option-cover'));
    await tapVisible(tester, find.text(_l.chooseCoverDesign));
    await tapVisible(tester, key('save-cover'));
    expect(container.read(libraryProvider).albumCovers.keys, [album]);
    expect(find.byType(GroupDetailScreen), findsNothing);

    await hold(tester, tile);
    await tapVisible(tester, key('option-play'));
    expect(container.read(playbackProvider).current?.albumId, album);
  });

  testWidgets('a playlist is edited from its cover, name, and card', (
    tester,
  ) async {
    final container = await mountInterface(tester);
    final id = container.read(libraryProvider.notifier).createPlaylist('Mix');
    await tapVisible(tester, find.text(_l.playlists));
    await tapVisible(tester, key('playlist-$id'));

    await tapVisible(tester, key('tap-cover'));
    await tapVisible(tester, find.text(_l.chooseCoverDesign));
    await tapVisible(tester, key('save-cover'));
    expect(container.read(libraryProvider).playlists.single.cover, isNotNull);

    await tapVisible(
      tester,
      find.descendant(
        of: find.byType(SectionTitle),
        matching: find.text('Mix'),
      ),
    );
    await tester.enterText(find.byType(EditableText), 'Fiesta');
    await tapVisible(tester, find.text(_l.save));
    expect(container.read(libraryProvider).playlists.single.name, 'Fiesta');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await hold(tester, key('playlist-$id'));
    await tapVisible(tester, key('option-delete'));
    await tapVisible(tester, find.widgetWithText(FilledButton, _l.delete));
    expect(container.read(libraryProvider).playlists, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('favorites join playlists and albums', (tester) async {
    final container = await mountInterface(tester);
    final library = container.read(libraryProvider.notifier)
      ..toggleAlbumFavorite(album);
    final id = library.createPlaylist('Mix');
    library.createPlaylist('Otra');
    await tapVisible(tester, find.text(_l.playlists));
    await tapVisible(tester, key('playlist-$id'));
    await tapVisible(tester, key('playlist-favorite'));
    expect(find.byTooltip(_l.removeFavorite), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tapVisible(tester, key('nav-2'));
    await tapVisible(tester, find.text(_l.playlistsAndAlbums));
    final tile = key('playlist-$id');
    expect(
      tester.getTopLeft(tile).dy,
      lessThan(tester.getTopLeft(find.byKey(ValueKey(album))).dy),
    );
    expect(find.text('Otra'), findsNothing);

    await hold(tester, tile);
    await tapVisible(tester, key('option-favorite'));
    expect(tile, findsNothing);
    expect(container.read(libraryProvider).playlists, hasLength(2));
    expect(find.byKey(ValueKey(album)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (size, scale, isStacked) in const [
    (Size(320, 700), 1.0, false),
    (Size(392, 700), 2.0, true),
  ]) {
    testWidgets('playlist buttons are equally wide at $size and ${scale}x', (
      tester,
    ) async {
      final container = await mountAdaptiveInterface(
        tester,
        size: size,
        scale: scale,
        language: 'es',
        theme: ThemeMode.dark,
        tracks: sampleTracks,
      );
      final id = container.read(libraryProvider.notifier).createPlaylist('Mix');
      openScreen(
        tester.element(find.byType(Scaffold).first),
        PlaylistDetailScreen(id: id),
      );
      await tester.pumpAndSettle();

      final play = tester.getRect(find.widgetWithText(FilledButton, _l.play));
      final add = tester.getRect(key('add-songs'));
      expect(play.size, add.size);
      expect(play.left, 20);
      expect(add.right, size.width - 20);
      expect(play.top < add.top, isStacked);
      expect(find.bySemanticsLabel(_l.addSongs), findsOneWidget);
    });
  }

  testWidgets('the cover of the mini-player opens the player', (tester) async {
    final container = await mountInterface(tester);
    container
        .read(playbackProvider.notifier)
        .open(sampleTracks, sampleTracks.first);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(MiniPlayer),
        matching: find.byType(CoverArt),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(PlayerScreen), findsOneWidget);
  });
}
