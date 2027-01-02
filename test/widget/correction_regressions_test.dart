import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/library/presentation/group_detail_screen.dart';
import 'package:musixflow/features/playback/application/playback_progress.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';
import 'package:musixflow/features/playback/presentation/playback_widgets.dart';
import 'package:musixflow/l10n/generated/app_localizations.dart';

import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  for (final language in ['en', 'es']) {
    testWidgets(
      'BR-03 rejects composed/decomposed duplicate names in $language',
      (tester) async {
        final container = await mountInterface(tester, language: language);
        final l = lookupAppLocalizations(Locale(language));
        container.read(libraryProvider.notifier).createPlaylist('Café');
        await tapVisible(tester, find.byKey(const ValueKey('nav-1')));
        await tapVisible(tester, find.byKey(const ValueKey('create-playlist')));
        await tester.enterText(
          find.byKey(const ValueKey('name-input')),
          'Cafe\u0301',
        );
        await tapVisible(tester, find.byKey(const ValueKey('save-name')));
        expect(find.text(l.duplicateName), findsOneWidget);
        expect(container.read(libraryProvider).playlists, hasLength(1));
      },
    );

    testWidgets(
      'BR-18 searches title, artist and album without matching genre in $language',
      (tester) async {
        await mountInterface(tester, language: language);
        final l = lookupAppLocalizations(Locale(language));
        final search = find.byKey(const ValueKey('search-input'));
        await tapVisible(tester, search);
        await tester.enterText(search, 'Electronic');
        await tester.pumpAndSettle();
        expect(find.text(l.noResults), findsOneWidget);
        expect(find.byType(TrackTile), findsNothing);
        await tester.enterText(search, 'despues');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey('library-track-t3')),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('library-track-t3')), findsOneWidget);
      },
    );

    testWidgets(
      'BR-08 separates same-title albums in details and favorites in $language',
      (tester) async {
        const tracks = [
          Track('a', 'First song', 'Artist A', 'Greatest Hits', '', 30, 0),
          Track('b', 'Second song', 'Artist B', 'Greatest Hits', '', 30, 1),
        ];
        final container = await mountInterface(
          tester,
          language: language,
          tracks: tracks,
        );
        final l = lookupAppLocalizations(Locale(language));
        await tapVisible(tester, find.text(l.albums));
        expect(find.byType(AlbumTile), findsNWidgets(2));
        await tapVisible(tester, find.byType(AlbumTile).first);
        expect(find.widgetWithText(TrackTile, 'First song'), findsOneWidget);
        expect(find.widgetWithText(TrackTile, 'Second song'), findsNothing);
        await tapVisible(tester, find.byTooltip(l.addFavorite));
        expect(container.read(libraryProvider).favoriteAlbums, {
          tracks.first.albumId,
        });
        await back(tester);
        await tapVisible(tester, find.byKey(const ValueKey('nav-2')));
        await tapVisible(tester, find.text(l.playlistsAndAlbums));
        expect(find.byType(AlbumTile), findsOneWidget);
        expect(
          tester.widget<AlbumTile>(find.byType(AlbumTile)).album.id,
          tracks.first.albumId,
        );
      },
    );

    testWidgets(
      'BR-06 album history survives fifty newer songs from one album in $language',
      (tester) async {
        final tracks = [
          const Track('old', 'Old song', 'Artist', 'Older album', '', 30, 0),
          for (var i = 0; i < 51; i++)
            Track('t$i', 'Song $i', 'Artist', 'Large album', '', 30, 1),
        ];
        final container = await mountInterface(
          tester,
          language: language,
          tracks: tracks,
        );
        final l = lookupAppLocalizations(Locale(language));
        final library = container.read(libraryProvider.notifier);
        for (final track in tracks) {
          library.recordHistory(track.id);
        }
        await tapVisible(tester, find.byKey(const ValueKey('nav-3')));
        await tapVisible(tester, find.text(l.albums));
        expect(find.text('Older album'), findsOneWidget);
        expect(find.text('Large album'), findsOneWidget);
      },
    );
  }

  testWidgets(
    'one continuous progress drag previews locally and sends one seek on release',
    (tester) async {
      final engine = InterfaceAudioEngine();
      final container = await mountInterface(tester, engine: engine);
      container
          .read(playbackProvider.notifier)
          .open(sampleTracks.take(3), sampleTracks.first);
      await tester.pumpAndSettle();
      await tapVisible(
        tester,
        find.descendant(
          of: find.byType(MiniPlayer),
          matching: find.byType(ListTile),
        ),
      );
      final slider = find.byKey(const ValueKey('playback-slider'));
      await tester.ensureVisible(slider);
      await tester.pumpAndSettle();
      final width = tester.getSize(slider).width;
      final gesture = await tester.startGesture(
        tester.getCenter(slider) - Offset(width * .4, 0),
      );
      await tester.pump();
      for (var i = 0; i < 57; i++) {
        await gesture.moveBy(Offset(width * .75 / 57, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(engine.soughtPositions, isEmpty);
      expect(tester.widget<Slider>(slider).value, greaterThan(0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(engine.soughtPositions, hasLength(1));
      expect(
        container.read(playbackPositionProvider),
        engine.soughtPositions.single.inSeconds,
      );
      expect(container.read(playbackProvider).current?.id, 't1');
      expect(container.read(playbackProvider).playing, isTrue);
    },
  );

  testWidgets('a new queue selection cancels an in-progress seek draft', (
    tester,
  ) async {
    final engine = InterfaceAudioEngine();
    final container = await mountInterface(tester, engine: engine);
    final playback = container.read(playbackProvider.notifier);
    playback.open(sampleTracks.take(3), sampleTracks.first);
    await tester.pumpAndSettle();
    await tapVisible(
      tester,
      find.descendant(
        of: find.byType(MiniPlayer),
        matching: find.byType(ListTile),
      ),
    );
    final slider = find.byKey(const ValueKey('playback-slider'));
    await tester.ensureVisible(slider);
    await tester.pumpAndSettle();
    final gesture = await tester.startGesture(tester.getCenter(slider));
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();
    playback.selectQueue(1);
    await tester.pump();
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(engine.soughtPositions, isEmpty);
    expect(container.read(playbackProvider).current?.id, 't2');
    expect(container.read(playbackPositionProvider), 0);
  });
}
