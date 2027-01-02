import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/features/collections/presentation/playlist_detail_screen.dart';
import 'package:musixflow/features/equalizer/application/equalizer_controller.dart';
import 'package:musixflow/features/equalizer/presentation/equalizer_screen.dart';
import 'package:musixflow/features/equalizer/presentation/presets_screen.dart';
import 'package:musixflow/features/home/presentation/home_screen.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/library/presentation/import_screen.dart';
import 'package:musixflow/features/library/presentation/library_view.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';
import 'package:musixflow/features/playback/presentation/playback_widgets.dart';
import 'package:musixflow/features/settings/presentation/settings_screens.dart';
import 'package:musixflow/l10n/generated/app_localizations.dart';
import 'package:musixflow/shared/widgets/common.dart';

import '../support/equalizer_fixture.dart';
import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;
  for (final configuration in [
    (size: const Size(280, 568), scale: 2.0),
    (size: const Size(320, 568), scale: 2.0),
    (size: const Size(360, 640), scale: 1.0),
    (size: const Size(430, 932), scale: 1.0),
    (size: const Size(640, 320), scale: 1.3),
    (size: const Size(640, 320), scale: 2.0),
    (size: const Size(800, 360), scale: 1.3),
    (size: const Size(768, 1024), scale: 2.0),
    (size: const Size(1440, 900), scale: 1.0),
  ]) {
    for (final language in ['en', 'es']) {
      for (final theme in [ThemeMode.dark, ThemeMode.light]) {
        testWidgets(
          'empty actions remain reachable at $configuration in $language, $theme',
          (tester) async {
            final container = await mountAdaptiveInterface(
              tester,
              size: configuration.size,
              scale: configuration.scale,
              language: language,
              theme: theme,
            );
            final l = lookupAppLocalizations(Locale(language));
            final rail = configuration.size.width >= 600;
            expect(
              find.byType(NavigationRail),
              rail ? findsOneWidget : findsNothing,
            );
            expect(
              find.byType(NavigationBar),
              rail ? findsNothing : findsOneWidget,
            );
            await tapVisible(tester, find.byKey(const ValueKey('nav-1')));
            expect(
              find.byKey(const ValueKey('create-playlist')),
              findsOneWidget,
            );
            await tapVisible(
              tester,
              find.byKey(const ValueKey('create-playlist')),
            );
            await tester.enterText(
              find.byKey(const ValueKey('name-input')),
              'Night',
            );
            await tapVisible(tester, find.byKey(const ValueKey('save-name')));
            expect(
              container.read(libraryProvider).playlists.single.name,
              'Night',
            );
            await back(tester);
            await tapVisible(tester, find.text('Night'));
            expect(find.byType(PlaylistDetailScreen), findsOneWidget);
            await back(tester);
            for (final tab in [2, 3]) {
              await tapVisible(tester, find.byKey(ValueKey('nav-$tab')));
              final songsBody = tab == 2
                  ? l.emptyFavoriteSongsBody
                  : l.emptyRecentSongsBody;
              final albumsBody = tab == 2
                  ? l.emptyFavoriteCollectionsBody
                  : l.emptyRecentAlbumsBody;
              await tester.scrollUntilVisible(
                find.text(songsBody),
                40,
                scrollable: find
                    .descendant(
                      of: find.byType(CustomScrollView),
                      matching: find.byType(Scrollable),
                    )
                    .first,
              );
              expect(find.text(songsBody), findsOneWidget);
              await tapVisible(
                tester,
                find.text(tab == 2 ? l.playlistsAndAlbums : l.albums),
              );
              expect(find.text(albumsBody), findsOneWidget);
              await tapVisible(tester, find.text(l.exploreLibrary));
              expect(find.byType(LibraryView), findsOneWidget);
            }
            await tapVisible(tester, find.text(l.importMusic));
            expect(find.text(l.scanLocalLibrary), findsOneWidget);
            await tapVisible(tester, find.text(l.goBack));
            expect(find.byType(ImportScreen), findsNothing);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  for (final configuration in [
    (size: const Size(430, 932), scale: 1.0),
    (size: const Size(320, 568), scale: 1.3),
    (size: const Size(1024, 768), scale: 1.3),
  ]) {
    for (final language in ['en', 'es']) {
      testWidgets(
        'equalizer actions stay fixed above playback at $configuration in $language',
        (tester) async {
          final container = await mountAdaptiveInterface(
            tester,
            size: configuration.size,
            scale: configuration.scale,
            language: language,
            theme: ThemeMode.dark,
            tracks: sampleTracks,
          );
          container
              .read(playbackProvider.notifier)
              .open(sampleTracks, sampleTracks.first);
          await tester.pumpAndSettle();
          openScreen(
            tester.element(find.byType(HomeScreen)),
            const EqualizerScreen(),
          );
          await tester.pumpAndSettle();
          final reset = find.byKey(const ValueKey('reset-equalizer'));
          final save = find.byKey(const ValueKey('save-equalizer'));
          final initialPosition = tester.getRect(save);
          expect(tester.widget<OutlinedButton>(reset).onPressed, isNull);
          expect(container.read(playbackProvider).playing, isTrue);
          expect(
            tester.getRect(find.byType(MiniPlayer)).height,
            greaterThanOrEqualTo(48),
          );
          container.read(equalizerProvider.notifier).setBand(0, 3);
          await tester.pumpAndSettle();
          final scroll = tester.state<ScrollableState>(
            find.byType(Scrollable).first,
          );
          scroll.position.jumpTo(scroll.position.maxScrollExtent);
          await tester.pumpAndSettle();
          expect(tester.getRect(save), initialPosition);
          expect(
            tester.getRect(save).bottom,
            lessThanOrEqualTo(tester.getRect(find.byType(MiniPlayer)).top),
          );
          await tester.tap(reset);
          await tester.pumpAndSettle();
          expect(
            container.read(equalizerProvider).bands.gains,
            everyElement(0),
          );
          await tester.tap(save);
          await tester.pumpAndSettle();
          expect(find.byKey(const ValueKey('name-input')), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  for (final language in ['en', 'es']) {
    testWidgets('compact equalizer exposes bands and presets in $language', (
      tester,
    ) async {
      await mountAdaptiveInterface(
        tester,
        size: const Size(640, 320),
        scale: 1.3,
        language: language,
        theme: ThemeMode.dark,
      );
      openScreen(
        tester.element(find.byType(HomeScreen)),
        const EqualizerScreen(),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Switch>(find.byKey(const ValueKey('eq-switch-compact')))
            .onChanged,
        isNotNull,
      );
      final band = find.byKey(const ValueKey('eq-band-0'));
      final viewport = find
          .descendant(
            of: find.byType(EqualizerScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      expect(
        tester.getRect(band).top,
        greaterThanOrEqualTo(tester.getRect(viewport).top),
      );
      expect(
        tester.getRect(band).bottom,
        lessThanOrEqualTo(tester.getRect(viewport).bottom),
      );
      await tapVisible(
        tester,
        find.byKey(const ValueKey('eq-presets-compact')),
      );
      expect(find.byType(PresetsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('rotation preserves the selected filter and settings access', (
    tester,
  ) async {
    await mountAdaptiveInterface(
      tester,
      size: const Size(430, 932),
      scale: 1,
      language: 'en',
      theme: ThemeMode.dark,
    );
    await tapVisible(tester, find.byKey(const ValueKey('nav-3')));
    await tapVisible(tester, find.text('Albums'));
    tester.view.physicalSize = const Size(932, 430);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Albums you play will appear here.'), findsOneWidget);
    await tapVisible(tester, find.text('Explore library'));
    await tapVisible(tester, find.byTooltip('Settings'));
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
