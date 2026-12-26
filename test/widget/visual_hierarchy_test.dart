import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/app/theme.dart';
import 'package:musixflow/features/library/presentation/library_screens.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';
import 'package:musixflow/features/playback/presentation/playback_widgets.dart';
import 'package:musixflow/features/settings/presentation/settings_screens.dart';
import 'package:musixflow/l10n/generated/app_localizations.dart';

import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

double contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance() + .05, b.computeLuminance() + .05);
  return x > y ? x / y : y / x;
}

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  for (final brightness in Brightness.values) {
    test('${brightness.name} text colors meet NFR-07 contrast', () {
      final c = appTheme(brightness).colorScheme;
      for (final surface in [
        c.surface,
        c.surfaceContainerLowest,
        c.surfaceContainerLow,
        c.surfaceContainerHigh,
      ]) {
        for (final text in [c.onSurface, c.onSurfaceVariant, c.error]) {
          expect(contrast(text, surface), greaterThanOrEqualTo(4.5));
        }
      }
      expect(contrast(c.favorite, c.surface), greaterThanOrEqualTo(4.5));
      expect(contrast(c.onPrimary, c.primary), greaterThanOrEqualTo(4.5));
      expect(contrast(c.onError, c.error), greaterThanOrEqualTo(4.5));
    });
  }

  for (final language in ['en', 'es']) {
    testWidgets('empty library hides controls that need songs in $language', (
      tester,
    ) async {
      await mountInterface(tester, language: language, tracks: const []);
      final l = lookupAppLocalizations(Locale(language));
      expect(find.byKey(const ValueKey('library-empty')), findsOneWidget);
      expect(find.byKey(const ValueKey('search-input')), findsNothing);
      expect(find.byType(ChoiceChip), findsNothing);
      expect(find.byTooltip(l.sort), findsNothing);
      expect(find.byKey(const ValueKey('toggle-library-layout')), findsNothing);
      await tapVisible(tester, find.text(l.importMusic));
      expect(find.byType(ImportScreen), findsOneWidget);
    });

    testWidgets('destinations are labeled and settings opens in $language', (
      tester,
    ) async {
      await mountInterface(tester, language: language);
      final l = lookupAppLocalizations(Locale(language));
      expect(find.byType(ChoiceChip), findsNWidgets(4));
      for (final label in [l.library, l.playlists, l.favorites, l.recentTab]) {
        expect(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(label),
          ),
          findsOneWidget,
        );
      }
      for (var tab = 0; tab < 4; tab++) {
        await tapVisible(tester, find.byKey(ValueKey('nav-$tab')));
        await tapVisible(tester, find.byTooltip(l.settings));
        expect(find.byType(SettingsScreen), findsOneWidget);
        await back(tester);
      }
    });
  }

  testWidgets('secondary screens dock the mini-player only when active', (
    tester,
  ) async {
    final container = await mountInterface(tester);
    await tapVisible(tester, find.byKey(const ValueKey('open-settings')));
    expect(find.byType(BottomDock), findsNothing);
    container
        .read(playbackProvider.notifier)
        .open(sampleTracks, sampleTracks.first);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(BottomDock),
        matching: find.byType(MiniPlayer),
      ),
      findsOneWidget,
    );
  });
}
