import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/app/preferences.dart';
import 'package:musixflow/features/collections/presentation/collection_screens.dart';
import 'package:musixflow/features/collections/presentation/playlists_view.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/library/presentation/library_view.dart';
import 'package:musixflow/features/playback/application/playback_progress.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';
import 'package:musixflow/features/playback/presentation/playback_widgets.dart';
import 'package:musixflow/features/playback/presentation/player_screen.dart';
import 'package:musixflow/features/playback/presentation/queue_screen.dart';

import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

Finder keyed(String key) => find.byKey(ValueKey(key));
Finder inPlayer(Finder finder) =>
    find.descendant(of: find.byType(PlayerScreen), matching: finder);

Future<ProviderContainer> openPausedPlayer(WidgetTester tester) async {
  final container = await mountInterface(tester);
  final playback = container.read(playbackProvider.notifier);
  playback.open(sampleTracks.take(3), sampleTracks[1]);
  await tester.pumpAndSettle();
  playback.togglePlay();
  playback.seek(30);
  await tester.pumpAndSettle();
  await tapVisible(
    tester,
    find.descendant(
      of: find.byType(MiniPlayer),
      matching: find.byType(ListTile),
    ),
  );
  return container;
}

Offset translation(WidgetTester tester, String key) {
  final value = tester.widget<Transform>(keyed(key)).transform.getTranslation();
  return Offset(value.x, value.y);
}

/// How far the current song is from its place.
double pageOffset(WidgetTester tester) =>
    tester.getCenter(keyed('player-artwork')).dx -
    tester.getCenter(find.byType(PlayerScreen)).dx;

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  for (final target in [
    'player-artwork',
    'player-track-title',
    'player-more',
  ]) {
    testWidgets('downward drag moves and fades the whole page from $target', (
      tester,
    ) async {
      final container = await openPausedPlayer(tester);
      final title = keyed('player-track-title');
      final header = keyed('minimize-player');
      final cover = keyed('player-artwork');
      final before = [
        tester.getTopLeft(title),
        tester.getTopLeft(header),
        tester.getTopLeft(cover),
      ];
      final route = ModalRoute.of(tester.element(find.byType(PlayerScreen)))!;
      expect(route.opaque, isFalse);
      final gesture = await tester.startGesture(
        tester.getCenter(keyed(target)),
      );
      await gesture.moveBy(const Offset(0, 25));
      await tester.pump();
      final artwork = tester.widget(cover);
      await gesture.moveBy(const Offset(0, 100));
      await tester.pump();
      final offset = translation(tester, 'player-surface-translation');
      expect(offset.dy, greaterThan(80));
      expect(identical(tester.widget(cover), artwork), isTrue);
      final after = [
        tester.getTopLeft(title),
        tester.getTopLeft(header),
        tester.getTopLeft(cover),
      ];
      for (var i = 0; i < before.length; i++) {
        expect(after[i].dy - before[i].dy, closeTo(offset.dy, .1));
      }
      expect(
        tester.widget<Opacity>(keyed('player-surface-opacity')).opacity,
        inExclusiveRange(0.0, 1.0),
      );
      expect(find.byType(PlayerScreen), findsOneWidget);
      expect(container.read(playbackPositionProvider), 30);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.byType(PlayerScreen), findsNothing);
      expect(container.read(playbackProvider).current?.id, 't2');
      expect(container.read(playbackProvider).playing, isFalse);
      expect(container.read(playbackPositionProvider), 30);
    });
  }

  for (final cancel in [false, true]) {
    testWidgets(
      'an unfinished or cancelled pull restores the full page ($cancel)',
      (tester) async {
        final container = await openPausedPlayer(tester);
        final gesture = await tester.startGesture(
          tester.getCenter(keyed('player-artwork')),
        );
        await gesture.moveBy(const Offset(0, 25));
        await tester.pump();
        await gesture.moveBy(Offset(0, cancel ? 120 : 24));
        await tester.pump();
        expect(
          translation(tester, 'player-surface-translation').dy,
          greaterThan(0),
        );
        if (cancel) {
          await gesture.cancel();
        } else {
          await tester.pump(const Duration(milliseconds: 200));
          await gesture.up();
        }
        await tester.pumpAndSettle();
        expect(translation(tester, 'player-surface-translation'), Offset.zero);
        expect(
          tester.widget<Opacity>(keyed('player-surface-opacity')).opacity,
          1,
        );
        expect(container.read(playbackPositionProvider), 30);
      },
    );
  }

  for (final target in [
    'player-track-title',
    'player-more',
    'player-favorite',
  ]) {
    testWidgets('horizontal paging previews and commits a song from $target', (
      tester,
    ) async {
      final container = await openPausedPlayer(tester);
      final gesture = await tester.startGesture(
        tester.getCenter(keyed(target)),
      );
      await gesture.moveBy(const Offset(-25, 0));
      await tester.pump();
      await gesture.moveBy(const Offset(-110, 0));
      await tester.pump();
      expect(pageOffset(tester), lessThan(-90));
      expect(
        tester.widget<Text>(keyed('preview-track-title')).data,
        sampleTracks[2].title,
      );
      expect(container.read(playbackProvider).current?.id, 't2');
      expect(container.read(playbackPositionProvider), 30);
      final page = tester.widget(keyed('player-artwork'));
      await gesture.moveBy(const Offset(-10, 0));
      await tester.pump();
      expect(identical(tester.widget(keyed('player-artwork')), page), isTrue);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(container.read(playbackProvider).current?.id, 't3');
      expect(container.read(playbackProvider).playing, isFalse);
      expect(container.read(libraryProvider).favorites, isNot(contains('t2')));
      expect(pageOffset(tester), closeTo(0, .1));
    });
  }

  testWidgets('short horizontal drag returns without selecting the preview', (
    tester,
  ) async {
    final container = await openPausedPlayer(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(keyed('player-track-title')),
    );
    await gesture.moveBy(const Offset(25, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(24, 0));
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      tester.widget<Text>(keyed('preview-track-title')).data,
      sampleTracks.first.title,
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(container.read(playbackProvider).current?.id, 't2');
    expect(container.read(playbackPositionProvider), 30);
    expect(pageOffset(tester), closeTo(0, .1));
  });

  testWidgets('the next song starts at once and enters from the right', (
    tester,
  ) async {
    final container = await openPausedPlayer(tester);
    await tester.tap(keyed('player-next'));
    await tester.pump();
    expect(container.read(playbackProvider).current?.id, 't3');
    await tester.pump(const Duration(milliseconds: 50));
    expect(pageOffset(tester), greaterThan(0));
    expect(
      tester.widget<Text>(keyed('preview-track-title')).data,
      sampleTracks[1].title,
    );
    await tester.pumpAndSettle();
    expect(pageOffset(tester), closeTo(0, .1));
    expect(keyed('preview-track-title'), findsNothing);

    await tester.tap(keyed('player-previous'));
    await tester.pumpAndSettle();
    await tester.tap(keyed('player-previous'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(pageOffset(tester), lessThan(0));
    await tester.pumpAndSettle();
  });

  testWidgets('quick taps on Next all count and never jump back', (
    tester,
  ) async {
    final container = await mountInterface(tester);
    container
        .read(playbackProvider.notifier)
        .open(sampleTracks, sampleTracks.first);
    await tester.pumpAndSettle();
    await tapVisible(
      tester,
      find.descendant(
        of: find.byType(MiniPlayer),
        matching: find.byType(ListTile),
      ),
    );
    final button = tester.getCenter(keyed('player-next'));
    for (var tap = 1; tap <= 5; tap++) {
      await tester.tapAt(button);
      await tester.pump();
      expect(
        (tester.getCenter(keyed('player-next')) - button).distance,
        lessThan(1),
      );
      expect(
        container.read(playbackProvider).current?.id,
        sampleTracks[tap].id,
      );
      expect(find.byIcon(Icons.pause_rounded), findsWidgets);
      var before = pageOffset(tester);
      for (var frame = 0; frame < 5; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(pageOffset(tester), lessThanOrEqualTo(before));
        before = pageOffset(tester);
      }
      expect(before, greaterThan(0));
    }
    await tester.pumpAndSettle();
    expect(pageOffset(tester), closeTo(0, .1));
    expect(container.read(playbackProvider).playing, isTrue);
  });

  testWidgets('landscape content scrolls before a downward pull minimizes', (
    tester,
  ) async {
    final container = await openPausedPlayer(tester);
    tester.view.physicalSize = const Size(800, 240);
    await tester.pumpAndSettle();
    final scrollable = inPlayer(find.byType(Scrollable)).first;
    final scroll = tester.state<ScrollableState>(scrollable).position;
    expect(scroll.maxScrollExtent, greaterThan(0));
    await tester.drag(scrollable, const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(scroll.pixels, greaterThan(0));
    expect(translation(tester, 'player-surface-translation'), Offset.zero);
    scroll.jumpTo(scroll.maxScrollExtent);
    await tester.pumpAndSettle();
    final before = scroll.pixels;
    final gesture = await tester.startGesture(tester.getCenter(scrollable));
    await gesture.moveBy(const Offset(0, 25));
    await tester.pump();
    await gesture.moveBy(const Offset(0, 30));
    await tester.pump();
    expect(scroll.pixels, lessThan(before));
    expect(translation(tester, 'player-surface-translation'), Offset.zero);
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(container.read(playbackPositionProvider), 30);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an external song change cancels a stale page transition', (
    tester,
  ) async {
    final container = await openPausedPlayer(tester);
    await tester.tap(keyed('player-next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    container.read(playbackProvider.notifier).selectQueue(0);
    await tester.pumpAndSettle();
    expect(container.read(playbackProvider).current?.id, 't1');
    expect(pageOffset(tester), closeTo(0, .1));
    expect(keyed('preview-track-title'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion preserves navigation with no translated frames', (
    tester,
  ) async {
    final container = await openPausedPlayer(tester);
    tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
      tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );
    await tester.pumpAndSettle();
    final gesture = await tester.startGesture(
      tester.getCenter(keyed('player-track-title')),
    );
    await gesture.moveBy(const Offset(-25, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-120, 0));
    await tester.pump();
    expect(pageOffset(tester), closeTo(0, .1));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(container.read(playbackProvider).current?.id, 't3');
  });

  testWidgets('accessible next action navigates and retains labeled controls', (
    tester,
  ) async {
    final container = await openPausedPlayer(tester);
    final handle = tester.ensureSemantics();
    try {
      await tester.pump();
      final node = tester.getSemantics(keyed('player-gestures'));
      final action = node
          .getSemanticsData()
          .customSemanticsActionIds!
          .firstWhere(
            (id) => CustomSemanticsAction.getAction(id)?.label == 'Siguiente',
          );
      node.owner!.performAction(node.id, SemanticsAction.customAction, action);
      await tester.pumpAndSettle();
      expect(container.read(playbackProvider).current?.id, 't3');
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    } finally {
      handle.dispose();
    }
  });

  testWidgets('white controls and red favorite reflect their actual state', (
    tester,
  ) async {
    final container = await openPausedPlayer(tester);
    var icon = tester.widget<Icon>(
      find.descendant(
        of: keyed('player-favorite'),
        matching: find.byType(Icon),
      ),
    );
    expect(icon.icon, Icons.favorite_outline_rounded);
    await tapVisible(tester, keyed('player-favorite'));
    icon = tester.widget<Icon>(
      find.descendant(
        of: keyed('player-favorite'),
        matching: find.byType(Icon),
      ),
    );
    expect(icon.icon, Icons.favorite_rounded);
    expect(icon.color, Colors.redAccent);
    expect(container.read(libraryProvider).favorites, contains('t2'));
    final context = tester.element(keyed('player-play'));
    final style = Theme.of(context).filledButtonTheme.style!;
    expect(style.backgroundColor!.resolve({}), Colors.white);
    expect(style.foregroundColor!.resolve({}), Colors.black);
    container.read(preferencesProvider.notifier).setTheme(ThemeMode.light);
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(keyed('player-play'))).brightness,
      Brightness.light,
    );
  });

  testWidgets('Queue opens the queue; Add to queue appends a song', (
    tester,
  ) async {
    final container = await openPausedPlayer(tester);
    container.read(preferencesProvider.notifier).setLanguage('en');
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(keyed('open-queue')).tooltip, 'Queue');
    final length = container.read(playbackProvider).entries.length;
    await tapVisible(tester, keyed('open-queue'));
    expect(find.byType(QueueScreen), findsOneWidget);
    expect(container.read(playbackProvider).entries, hasLength(length));
    await back(tester);
    await tapVisible(tester, keyed('player-more'));
    expect(find.text('Add to queue'), findsOneWidget);
    await tapVisible(tester, keyed('option-queue'));
    expect(container.read(playbackProvider).entries, hasLength(length + 1));
    expect(container.read(playbackProvider).entries.last.trackId, 't2');
  });

  testWidgets('cold startup mounts only the library and retains visited tabs', (
    tester,
  ) async {
    await mountInterface(tester);
    expect(find.byType(LibraryView, skipOffstage: false), findsOneWidget);
    for (final type in [PlaylistsView, FavoritesView, RecentView]) {
      expect(find.byType(type, skipOffstage: false), findsNothing);
    }
    await tapVisible(tester, keyed('nav-3'));
    final original = tester.element(find.byType(RecentView));
    await tapVisible(tester, keyed('nav-0'));
    await tapVisible(tester, keyed('nav-3'));
    expect(
      identical(tester.element(find.byType(RecentView)), original),
      isTrue,
    );
  });

  testWidgets('remembering playback reuses the filtered and sorted library', (
    tester,
  ) async {
    final container = await mountInterface(tester);
    final row = keyed('library-track-t1');
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    final original = tester.widget<TrackTile>(row).collection;
    container.read(libraryProvider.notifier).remember('t1');
    await tester.pumpAndSettle();
    expect(
      identical(tester.widget<TrackTile>(row).collection, original),
      isTrue,
    );
  });
}
