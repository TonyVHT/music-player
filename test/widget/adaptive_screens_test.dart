import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/app/app.dart';
import 'package:musixflow/app/preferences.dart';
import 'package:musixflow/features/collections/presentation/playlist_detail_screen.dart';
import 'package:musixflow/features/collections/presentation/select_songs_screen.dart';
import 'package:musixflow/features/equalizer/presentation/band_tuning_screen.dart';
import 'package:musixflow/features/equalizer/presentation/equalizer_screen.dart';
import 'package:musixflow/features/equalizer/presentation/presets_screen.dart';
import 'package:musixflow/features/home/presentation/home_screen.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/library/presentation/group_detail_screen.dart';
import 'package:musixflow/features/library/presentation/import_screen.dart';
import 'package:musixflow/features/library/presentation/track_grid_tile.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';
import 'package:musixflow/features/playback/presentation/player_screen.dart';
import 'package:musixflow/features/playback/presentation/queue_screen.dart';
import 'package:musixflow/features/settings/presentation/settings_screens.dart';
import 'package:musixflow/shared/widgets/common.dart';

import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

Future<void> inspectScrollable(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  for (var i = 0; i < 4; i++) {
    final scroll = tester.state<ScrollableState>(
      find
          .byElementPredicate(
            (element) =>
                element.widget is Scrollable &&
                (element.widget as Scrollable).axisDirection ==
                    AxisDirection.down &&
                element.findAncestorWidgetOfExactType<NavigationRail>() == null,
          )
          .first,
    );
    scroll.position.jumpTo(scroll.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }
}

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;
  for (final configuration in [
    (size: const Size(360, 760), scale: 1.0, platform: TargetPlatform.android),
    (size: const Size(320, 568), scale: 2.0, platform: TargetPlatform.android),
    (size: const Size(568, 320), scale: 1.0, platform: TargetPlatform.android),
    (size: const Size(568, 320), scale: 1.5, platform: TargetPlatform.android),
    (size: const Size(568, 320), scale: 2.0, platform: TargetPlatform.android),
    (size: const Size(800, 360), scale: 1.3, platform: TargetPlatform.android),
    (size: const Size(640, 320), scale: 1.3, platform: TargetPlatform.iOS),
    (size: const Size(430, 932), scale: 1.0, platform: TargetPlatform.iOS),
    (size: const Size(768, 1024), scale: 2.0, platform: TargetPlatform.iOS),
    (size: const Size(1024, 768), scale: 1.3, platform: TargetPlatform.iOS),
  ]) {
    for (final language in ['es', 'en']) {
      testWidgets(
        'all routes scroll with ${configuration.size}, ${configuration.scale}, ${configuration.platform}, $language',
        (tester) async {
          rootBundle.clear();
          debugDefaultTargetPlatformOverride = configuration.platform;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          tester.view.physicalSize = configuration.size;
          tester.view.devicePixelRatio = 1;
          tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
          addTearDown(tester.view.reset);
          final container = interfaceContainer();
          addTearDown(container.dispose);
          container.read(preferencesProvider.notifier).setLanguage(language);
          final controller = container.read(playbackProvider.notifier);
          controller.open(sampleTracks, sampleTracks.first);
          await tester.pump();
          controller.togglePlay();
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MediaQuery.fromView(
                view: tester.view,
                child: Builder(
                  builder: (context) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(configuration.scale),
                    ),
                    child: const App(),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          for (var tab = 0; tab < 4; tab++) {
            await tester.tap(find.byKey(ValueKey('nav-$tab')));
            await tester.pumpAndSettle();
            await inspectScrollable(tester);
            if (tab == 0) {
              container
                  .read(preferencesProvider.notifier)
                  .setLibraryLayout(LibraryLayout.grid);
              await tester.pumpAndSettle();
              await inspectScrollable(tester);
              final tiles = find
                  .byType(TrackGridTile)
                  .evaluate()
                  .map((element) => (element.renderObject! as RenderBox).size)
                  .toList();
              expect(tiles, isNotEmpty);
              for (final tile in tiles) {
                expect(tile.width, closeTo(tile.height, .01));
                expect(tile, tiles.first);
              }
              container
                  .read(preferencesProvider.notifier)
                  .setLibraryLayout(LibraryLayout.list);
              await tester.pumpAndSettle();
            }
          }
          final homeContext = tester.element(find.byType(HomeScreen));
          final playlistId = container
              .read(libraryProvider.notifier)
              .createPlaylist('Adaptive');
          container.read(libraryProvider.notifier).addTracks(playlistId, [
            't1',
            't2',
          ]);
          final screens = <Widget>[
            const GroupDetailScreen(
              name: 'Horizonte',
              kind: GroupKind.album,
              albumId: (name: 'horizonte', artist: 'mar de fondo'),
            ),
            const GroupDetailScreen(
              name: 'Mar de Fondo',
              kind: GroupKind.artist,
            ),
            const GroupDetailScreen(name: 'Indie', kind: GroupKind.genre),
            PlaylistDetailScreen(id: playlistId),
            SelectSongsScreen(playlistId: playlistId),
            const SettingsScreen(),
            const PlayerScreen(),
            const QueueScreen(),
            const EqualizerScreen(),
            const PresetsScreen(),
            const BandTuningScreen(),
            const ImportScreen(),
            const UpdatesScreen(),
            const AboutScreen(),
            const LicensesScreen(),
            const LegalTextScreen(title: 'GPL', asset: 'LICENSE'),
          ];
          for (final screen in screens) {
            openScreen(homeContext, screen);
            await tester.pump();
            if (screen is LegalTextScreen) {
              await tester.runAsync(() => rootBundle.loadString(screen.asset));
            }
            await tester.pumpAndSettle();
            await inspectScrollable(tester);
            final minimize = find.byKey(const ValueKey('minimize-player'));
            await tester.tap(
              minimize.evaluate().isEmpty ? find.byType(BackButton) : minimize,
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
        },
      );
    }
  }
}
