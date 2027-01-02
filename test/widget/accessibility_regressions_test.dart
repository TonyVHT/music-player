import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/app/app.dart';
import 'package:musixflow/app/preferences.dart';
import 'package:musixflow/features/equalizer/application/equalizer_controller.dart';
import 'package:musixflow/features/equalizer/presentation/equalizer_screen.dart';
import 'package:musixflow/features/home/presentation/home_screen.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/l10n/generated/app_localizations.dart';
import 'package:musixflow/shared/widgets/common.dart';

import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

class _PartialLibrary extends LibraryController {
  @override
  LibraryState build() =>
      LibraryState(tracks: sampleTracks, favorites: ['t1'], history: ['t1']);
}

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;
  for (final language in ['en', 'es']) {
    testWidgets('filter tap nodes announce selection in $language', (
      tester,
    ) async {
      await mountInterface(tester, language: language, tracks: const []);
      final semantics = tester.ensureSemantics();
      try {
        final l = lookupAppLocalizations(Locale(language));
        for (final tab in [2, 3]) {
          await tapVisible(tester, find.byKey(ValueKey('nav-$tab')));
          var songs = tester
              .getSemantics(find.text(l.songs))
              .getSemanticsData();
          expect(songs.hasAction(ui.SemanticsAction.tap), isTrue);
          expect(songs.flagsCollection.isSelected, ui.Tristate.isTrue);
          final label = tab == 2 ? l.playlistsAndAlbums : l.albums;
          await tapVisible(tester, find.text(label));
          final albums = tester
              .getSemantics(find.text(label))
              .getSemanticsData();
          expect(albums.hasAction(ui.SemanticsAction.tap), isTrue);
          expect(albums.flagsCollection.isSelected, ui.Tristate.isTrue);
          songs = tester.getSemantics(find.text(l.songs)).getSemanticsData();
          expect(songs.flagsCollection.isSelected, ui.Tristate.isFalse);
        }
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('a long filter label wraps inside the screen in $language', (
      tester,
    ) async {
      const size = Size(320, 568);
      await mountAdaptiveInterface(
        tester,
        size: size,
        scale: 2,
        language: language,
        theme: ThemeMode.dark,
      );
      final l = lookupAppLocalizations(Locale(language));
      await tapVisible(tester, find.byKey(const ValueKey('nav-2')));
      for (final label in [l.songs, l.playlistsAndAlbums]) {
        final bounds = tester.getRect(find.text(label));
        expect(bounds.left, greaterThan(20));
        expect(bounds.right, lessThan(size.width - 20));
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('large filter labels stay on one line in $language', (
      tester,
    ) async {
      await mountAdaptiveInterface(
        tester,
        size: const Size(320, 568),
        scale: 2,
        language: language,
        theme: ThemeMode.dark,
      );
      final l = lookupAppLocalizations(Locale(language));
      await tapVisible(tester, find.byKey(const ValueKey('nav-3')));
      for (final label in [l.songs, l.albums]) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(label),
        );
        final boxes = paragraph.getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: label.length),
        );
        expect(boxes.map((box) => box.top).toSet(), hasLength(1));
        expect(boxes.last.right, lessThanOrEqualTo(paragraph.size.width + .1));
      }
    });

    for (final size in [const Size(640, 320), const Size(1024, 768)]) {
      testWidgets(
        'rail labels and Android tap targets work at $size in $language',
        (tester) async {
          await mountAdaptiveInterface(
            tester,
            size: size,
            scale: 1.3,
            language: language,
            theme: ThemeMode.dark,
          );
          final semantics = tester.ensureSemantics();
          try {
            final l = lookupAppLocalizations(Locale(language));
            for (final label in [
              l.library,
              l.playlists,
              l.favorites,
              l.recentTab,
            ]) {
              final text = find.descendant(
                of: find.byType(NavigationRail),
                matching: find.text(label),
              );
              expect(text, findsOneWidget);
              expect(tester.getSize(text).height, greaterThan(0));
            }
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await tapVisible(tester, find.byKey(const ValueKey('nav-1')));
            final selected = tester
                .getSemantics(
                  find.descendant(
                    of: find.byType(NavigationRail),
                    matching: find.text(l.playlists),
                  ),
                )
                .getSemanticsData();
            expect(selected.flagsCollection.isSelected, ui.Tristate.isTrue);
            expect(selected.hasAction(ui.SemanticsAction.tap), isTrue);
          } finally {
            semantics.dispose();
          }
        },
      );
    }

    for (final configuration in [
      (size: const Size(844, 390), scale: 1.0),
      (size: const Size(1024, 768), scale: 1.3),
      (size: const Size(768, 1024), scale: 2.0),
    ]) {
      testWidgets(
        'rail destinations fill the safe height at $configuration in $language',
        (tester) async {
          await mountAdaptiveInterface(
            tester,
            size: configuration.size,
            scale: configuration.scale,
            language: language,
            theme: ThemeMode.dark,
          );
          final rail = find.byType(NavigationRail);
          final targets = <Rect>[];
          for (var i = 0; i < 4; i++) {
            final target = find
                .ancestor(
                  of: find.byKey(ValueKey('nav-$i')),
                  matching: find.byWidgetPredicate(
                    (widget) => widget is InkResponse,
                  ),
                )
                .first;
            final bounds = tester.getRect(target);
            targets.add(bounds);
            expect(bounds.height, greaterThanOrEqualTo(48));
            expect(bounds.width, greaterThanOrEqualTo(48));
          }
          final usableHeight = tester.getRect(rail).height - 24;
          expect(
            targets.last.bottom - targets.first.top,
            greaterThanOrEqualTo(usableHeight * .95),
          );
          final step = targets[1].center.dy - targets[0].center.dy;
          for (var i = 2; i < targets.length; i++) {
            expect(
              targets[i].center.dy - targets[i - 1].center.dy,
              closeTo(step, 1),
            );
          }
          // The expanded part of each destination must also accept taps.
          await tapVisible(tester, find.byKey(const ValueKey('nav-3')));
          for (var i = 0; i < targets.length; i++) {
            await tester.tapAt(
              Offset(targets[i].center.dx, targets[i].top + 8),
            );
            await tester.pumpAndSettle();
            expect(tester.widget<NavigationRail>(rail).selectedIndex, i);
          }
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets(
      'short rails scroll enlarged destinations into reach in $language',
      (tester) async {
        await mountAdaptiveInterface(
          tester,
          size: const Size(640, 320),
          scale: 2,
          language: language,
          theme: ThemeMode.dark,
        );
        final rail = find.byType(NavigationRail);
        final scroll = tester.state<ScrollableState>(
          find.descendant(of: rail, matching: find.byType(Scrollable)).first,
        );
        expect(scroll.position.maxScrollExtent, greaterThan(0));
        final semantics = tester.ensureSemantics();
        try {
          final l = lookupAppLocalizations(Locale(language));
          final labels = [l.library, l.playlists, l.favorites, l.recentTab];
          for (var i = 0; i < labels.length; i++) {
            final label = find.descendant(
              of: rail,
              matching: find.text(labels[i]),
            );
            await tapVisible(tester, label);
            expect(tester.widget<NavigationRail>(rail).selectedIndex, i);
            expect(
              tester
                  .getSemantics(label)
                  .getSemanticsData()
                  .flagsCollection
                  .isSelected,
              ui.Tristate.isTrue,
            );
          }
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        } finally {
          semantics.dispose();
        }
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('compact equalizer shows the selected preset in $language', (
      tester,
    ) async {
      final container = await mountAdaptiveInterface(
        tester,
        size: const Size(640, 320),
        scale: 1.3,
        language: language,
        theme: ThemeMode.dark,
      );
      container.read(equalizerProvider.notifier).selectPreset('Rock');
      openScreen(
        tester.element(find.byType(HomeScreen)),
        const EqualizerScreen(),
      );
      await tester.pumpAndSettle();
      expect(find.text('Rock'), findsOneWidget);
    });
  }

  for (final size in [const Size(430, 932), const Size(1024, 768)]) {
    for (final tab in [2, 3]) {
      testWidgets(
        'filter position and focus survive empty transitions at $size, tab $tab',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final container = ProviderContainer(
            overrides: [libraryProvider.overrideWith(_PartialLibrary.new)],
          );
          addTearDown(container.dispose);
          container.read(preferencesProvider.notifier).setLanguage('en');
          await tester.pumpWidget(
            UncontrolledProviderScope(container: container, child: const App()),
          );
          await tester.pumpAndSettle();
          await tapVisible(tester, find.byKey(ValueKey('nav-$tab')));
          final albums = find.text(
            tab == 2 ? 'Playlists and albums' : 'Albums',
          );
          final initial = tester.getRect(albums);
          final focus = Focus.of(tester.element(albums));
          focus.requestFocus();
          await tester.pump();
          expect(focus.hasFocus, isTrue);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
          final l = lookupAppLocalizations(const Locale('en'));
          expect(
            find.text(
              tab == 2
                  ? l.emptyFavoriteCollectionsBody
                  : l.emptyRecentAlbumsBody,
            ),
            findsOneWidget,
          );
          expect(tester.getRect(albums), initial);
          expect(focus.hasFocus, isTrue);
          expect(Focus.of(tester.element(albums)), same(focus));
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
