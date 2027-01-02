import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/app/preferences.dart';
import 'package:musixflow/app/theme.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/equalizer/presentation/equalizer_screen.dart';
import 'package:musixflow/l10n/generated/app_localizations.dart';
import 'package:musixflow/shared/widgets/designed_cover.dart';

import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

final _l = lookupAppLocalizations(const Locale('es'));

void main() {
  final tile = find.byKey(ValueKey('library-track-${sampleTracks.first.id}'));

  testWidgets('a dot marks the active playback modes', (tester) async {
    await mountInterface(tester);
    await tapVisible(tester, tile);
    Finder dot(String label) => find.descendant(
      of: find.byTooltip(label),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            (widget.decoration as BoxDecoration?)?.shape == BoxShape.circle,
      ),
    );
    expect(dot(_l.shuffle), findsNothing);
    expect(dot(_l.repeatOff), findsNothing);

    await tapVisible(tester, find.byTooltip(_l.shuffle));
    await tapVisible(tester, find.byTooltip(_l.repeatOff));
    expect(dot(_l.shuffle), findsOneWidget);
    expect(dot(_l.repeatAll), findsOneWidget);
    await tapVisible(tester, find.byTooltip(_l.repeatAll));
    expect(dot(_l.repeatOne), findsOneWidget);
  });

  testWidgets('the seek thumb stays within the track', (tester) async {
    await mountInterface(tester);
    await tapVisible(tester, tile);
    final slider = find.byKey(const ValueKey('playback-slider'));
    final box = tester.getRect(slider);
    // The track has margins of 20, and the thumb a radius of 10.
    expect(
      tester.renderObject(slider),
      paints..circle(x: box.left + 30, radius: 10),
    );
  });

  testWidgets('the player opens the equalizer', (tester) async {
    await mountInterface(tester);
    await tapVisible(tester, tile);
    await tapVisible(tester, find.byKey(const ValueKey('open-equalizer')));
    expect(find.byType(EqualizerScreen), findsOneWidget);
  });

  testWidgets('the default cover follows the theme', (tester) async {
    final first = sampleTracks.first;
    final container = await mountInterface(
      tester,
      tracks: [
        Track(first.id, first.title, '', '', '', first.seconds, first.art),
      ],
    );
    for (final (mode, brightness) in [
      (ThemeMode.light, Brightness.light),
      (ThemeMode.dark, Brightness.dark),
    ]) {
      container.read(preferencesProvider.notifier).setTheme(mode);
      await tester.pumpAndSettle();
      final cover = tester.widget<DesignedCoverArt>(
        find.descendant(of: tile, matching: find.byType(DesignedCoverArt)),
      );
      expect(cover.color, defaultCoverColor(brightness));
    }
  });

  testWidgets('a group shows its name in the bar once its heading leaves', (
    tester,
  ) async {
    await mountInterface(tester);
    await tapVisible(tester, find.text(_l.artists));
    await tapVisible(tester, find.text(sampleTracks.first.artist).first);
    tester.view.physicalSize = const Size(430, 500);
    await tester.pumpAndSettle();
    double opacity() => tester
        .widget<AnimatedOpacity>(
          find.descendant(
            of: find.byType(AppBar).last,
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;
    expect(opacity(), 0);

    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(opacity(), 1);
    await tester.drag(find.byType(ListView).last, const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(opacity(), 0);
  });

  testWidgets('the system navigation bar follows the theme', (tester) async {
    final container = await mountInterface(tester);
    for (final (mode, brightness, icons) in [
      (ThemeMode.light, Brightness.light, Brightness.dark),
      (ThemeMode.dark, Brightness.dark, Brightness.light),
    ]) {
      container.read(preferencesProvider.notifier).setTheme(mode);
      await tester.pumpAndSettle();
      final style = SystemChrome.latestStyle!;
      expect(
        style.systemNavigationBarColor,
        appTheme(brightness).colorScheme.surfaceContainerLowest,
      );
      expect(style.systemNavigationBarIconBrightness, icons);
    }
  });
}
