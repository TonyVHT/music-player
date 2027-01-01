import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/features/collections/presentation/playlist_detail_screen.dart';
import 'package:musixflow/features/equalizer/application/equalizer_controller.dart';
import 'package:musixflow/features/equalizer/presentation/equalizer_screen.dart';
import 'package:musixflow/features/home/presentation/home_screen.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';
import 'package:musixflow/features/playback/presentation/playback_widgets.dart';
import 'package:musixflow/shared/widgets/common.dart';

import '../support/equalizer_fixture.dart';
import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;
  for (final language in ['en', 'es']) {
    for (final configuration in [
      (size: const Size(568, 320), scale: 1.0),
      (size: const Size(568, 320), scale: 1.5),
      (size: const Size(568, 320), scale: 2.0),
      (size: const Size(640, 320), scale: 1.5),
      (size: const Size(640, 320), scale: 2.0),
      (size: const Size(800, 360), scale: 1.0),
      (size: const Size(800, 360), scale: 2.0),
      (size: const Size(844, 390), scale: 1.0),
      (size: const Size(844, 390), scale: 2.0),
    ]) {
      testWidgets(
        'equalizer retains usable space during playback at $configuration in $language',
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
          final viewport = find
              .descendant(
                of: find.byType(EqualizerScreen),
                matching: find.byType(Scrollable),
              )
              .first;
          expect(container.read(playbackProvider).playing, isTrue);
          expect(
            tester.getRect(find.byType(MiniPlayer)).height,
            greaterThanOrEqualTo(48),
          );
          // Enough room for a full 48 dp slider plus 16 dp above and below it.
          expect(tester.getRect(viewport).height, greaterThanOrEqualTo(80));
          for (var i = 0; i < 10; i++) {
            final band = find.byKey(ValueKey('eq-band-$i'));
            final row = find.byKey(ValueKey('eq-band-row-$i'));
            if (row.evaluate().isEmpty) {
              await tester.scrollUntilVisible(
                row,
                120,
                scrollable: viewport,
                maxScrolls: 40,
              );
            }
            await tester.ensureVisible(row);
            await tester.pumpAndSettle();
            final visible = tester.getRect(viewport);
            final bounds = tester.getRect(row);
            expect(bounds.top, greaterThanOrEqualTo(visible.top - .1));
            expect(bounds.bottom, lessThanOrEqualTo(visible.bottom + .1));
            await tester.drag(band, const Offset(32, 0));
            await tester.pumpAndSettle();
            expect(container.read(equalizerProvider).bands.gains[i], isNot(0));
          }
          expect(find.byType(MiniPlayer), findsOneWidget);
          expect(container.read(playbackProvider).playing, isTrue);
          await tapVisible(
            tester,
            find.byKey(const ValueKey('reset-equalizer')),
          );
          expect(
            container.read(equalizerProvider).bands.gains,
            everyElement(0),
          );
          await tapVisible(
            tester,
            find.byKey(const ValueKey('save-equalizer')),
          );
          expect(find.byKey(const ValueKey('name-input')), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    for (final configuration in [
      (size: const Size(320, 568), scale: 1.0),
      (size: const Size(320, 568), scale: 2.0),
      (size: const Size(360, 640), scale: 1.3),
      (size: const Size(360, 640), scale: 2.0),
      (size: const Size(430, 932), scale: 2.0),
      (size: const Size(768, 1024), scale: 2.0),
    ]) {
      testWidgets(
        'single-column playlists expose their names at $configuration in $language',
        (tester) async {
          final container = await mountAdaptiveInterface(
            tester,
            size: configuration.size,
            scale: configuration.scale,
            language: language,
            theme: ThemeMode.dark,
          );
          container.read(libraryProvider.notifier)
            ..createPlaylist('Night')
            ..createPlaylist('Focus');
          await tapVisible(tester, find.byKey(const ValueKey('nav-1')));
          final create = find.byKey(const ValueKey('create-playlist'));
          final icon = find.descendant(of: create, matching: find.byType(Icon));
          final material = tester.widget<Material>(
            find.descendant(of: create, matching: find.byType(Material)).first,
          );
          final luminances = [
            IconTheme.of(tester.element(icon)).color!.computeLuminance() + .05,
            material.color!.computeLuminance() + .05,
          ]..sort();
          expect(luminances.last / luminances.first, greaterThanOrEqualTo(4.5));
          final name = find.text('Night');
          final card = find
              .ancestor(of: name, matching: find.byType(Card))
              .first;
          // The name starts within the first 48 dp, even with enlarged text.
          expect(
            tester.getRect(name).top - tester.getRect(card).top,
            lessThanOrEqualTo(48),
          );
          final navigation = find.byType(NavigationBar);
          final visibleBottom = navigation.evaluate().isEmpty
              ? configuration.size.height - 24
              : tester.getRect(navigation).top;
          expect(tester.getRect(name).bottom, lessThanOrEqualTo(visibleBottom));
          await tapVisible(tester, name);
          expect(find.byType(PlaylistDetailScreen), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
