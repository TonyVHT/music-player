import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/app/preferences.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/library/presentation/library_screens.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';
import 'package:musixflow/features/playback/presentation/playback_widgets.dart';
import 'package:musixflow/features/playback/presentation/player_screen.dart';

import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

Future<void> openMiniPlayer(WidgetTester tester) => tapVisible(
  tester,
  find.descendant(of: find.byType(MiniPlayer), matching: find.byType(ListTile)),
);

Future<void> top(WidgetTester tester) async {
  tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position
      .jumpTo(0);
  await tester.pumpAndSettle();
}

Future<void> dragRow(
  WidgetTester tester,
  Finder handle,
  Offset movement,
) async {
  final gesture = await tester.startGesture(tester.getCenter(handle));
  await tester.pump();
  for (var step = 0; step < 12; step++) {
    await gesture.moveBy(movement / 12);
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pump(const Duration(milliseconds: 300));
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  testWidgets(
    'first visit welcomes; recent artwork resumes the song and opens its album',
    (tester) async {
      final container = await mountInterface(tester);
      expect(find.byKey(const ValueKey('library-welcome')), findsOneWidget);
      expect(find.byKey(const ValueKey('library-recent')), findsNothing);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(IconButton),
        ),
        findsNothing,
      );
      await tapVisible(tester, find.byKey(const ValueKey('library-track-t1')));
      final controller = container.read(playbackProvider.notifier);
      controller.seek(37);
      controller.togglePlay();
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const ValueKey('minimize-player')));
      await top(tester);
      expect(find.byKey(const ValueKey('library-recent')), findsOneWidget);
      expect(find.byKey(const ValueKey('library-welcome')), findsNothing);
      await tapVisible(tester, find.byKey(const ValueKey('open-last-album')));
      expect(find.byType(GroupDetailScreen), findsOneWidget);
      expect(container.read(playbackProvider).playing, isFalse);
      await back(tester);
      await top(tester);
      await tapVisible(tester, find.byKey(const ValueKey('resume-last')));
      expect(
        container.read(playbackPositionProvider),
        inInclusiveRange(37, 39),
      );
      expect(container.read(playbackProvider).playing, isTrue);
      expect(find.byType(PlayerScreen), findsOneWidget);
    },
  );

  testWidgets(
    'inline search clears and list/grid use the same long-press menu',
    (tester) async {
      final container = await mountInterface(tester);
      await tapVisible(tester, find.byKey(const ValueKey('search-input')));
      await tester.enterText(
        find.byKey(const ValueKey('search-input')),
        'orbita',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('library-track-t4')), findsOneWidget);
      expect(find.byKey(const ValueKey('library-track-t1')), findsNothing);
      await tapVisible(tester, find.byTooltip('Limpiar búsqueda'));
      await tapVisible(
        tester,
        find.byKey(const ValueKey('library-track-t1')).hitTestable(),
      );
      await tapVisible(tester, find.byKey(const ValueKey('minimize-player')));
      await top(tester);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('library-track-t1')),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.longPress(find.byKey(const ValueKey('library-track-t1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('option-next')), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await top(tester);
      await tapVisible(
        tester,
        find.byKey(const ValueKey('toggle-library-layout')),
      );
      expect(
        container.read(preferencesProvider).libraryLayout,
        LibraryLayout.grid,
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('grid-track-t1')),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      final sizes = find
          .byType(TrackGridTile)
          .evaluate()
          .map((element) => (element.renderObject! as RenderBox).size)
          .toList();
      expect(sizes.length, greaterThanOrEqualTo(2));
      for (final size in sizes) {
        expect(size.width, closeTo(size.height, .01));
        expect(size, sizes.first);
      }
      await tester.longPress(find.byKey(const ValueKey('grid-track-t1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('option-next')), findsOneWidget);
      expect(find.byKey(const ValueKey('option-playlist')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'right/left swipes navigate within bounds and down/up preserve the session',
    (tester) async {
      final container = await mountInterface(tester);
      final controller = container.read(playbackProvider.notifier);
      controller.open(sampleTracks.take(3), sampleTracks.first);
      await tester.pumpAndSettle();
      await openMiniPlayer(tester);
      final artwork = find.byKey(const ValueKey('player-artwork'));
      await tester.drag(artwork, const Offset(140, 0));
      await tester.pumpAndSettle();
      expect(container.read(playbackProvider).current?.id, 't2');
      controller.togglePlay();
      controller.seek(30);
      await tester.pumpAndSettle();
      await tester.drag(artwork, const Offset(-140, 0));
      await tester.pumpAndSettle();
      expect(container.read(playbackProvider).current?.id, 't1');
      expect(container.read(playbackProvider).playing, isFalse);
      controller.seek(27);
      await tester.pumpAndSettle();
      await tester.drag(artwork, const Offset(-140, 0));
      await tester.pumpAndSettle();
      expect(container.read(playbackPositionProvider), 27);
      expect(container.read(playbackProvider).current?.id, 't1');
      controller.open(sampleTracks.take(3), sampleTracks[2]);
      await tester.pumpAndSettle();
      controller.togglePlay();
      controller.seek(18);
      await tester.pumpAndSettle();
      await tester.drag(artwork, const Offset(140, 0));
      await tester.pumpAndSettle();
      expect(container.read(playbackPositionProvider), 18);
      expect(container.read(playbackProvider).current?.id, 't3');
      await tester.drag(artwork, const Offset(0, 140));
      await tester.pumpAndSettle();
      expect(find.byType(PlayerScreen), findsNothing);
      expect(find.byType(MiniPlayer), findsOneWidget);
      expect(container.read(playbackPositionProvider), 18);
      await tester.drag(
        find.byKey(const ValueKey('mini-gestures')),
        const Offset(0, -100),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PlayerScreen), findsOneWidget);
      expect(container.read(playbackPositionProvider), 18);
      expect(container.read(playbackProvider).playing, isFalse);
    },
  );

  testWidgets(
    'slider dragging seeks without changing the song; EQ lives in the menu',
    (tester) async {
      final container = await mountInterface(tester);
      final controller = container.read(playbackProvider.notifier);
      controller.open(sampleTracks.take(3), sampleTracks[1]);
      await tester.pumpAndSettle();
      controller.togglePlay();
      await tester.pumpAndSettle();
      await openMiniPlayer(tester);
      final slider = find.byKey(const ValueKey('playback-slider'));
      await tester.ensureVisible(slider);
      await tester.pumpAndSettle();
      await tester.drag(slider, const Offset(100, 0));
      await tester.pumpAndSettle();
      expect(container.read(playbackProvider).current?.id, 't2');
      expect(container.read(playbackPositionProvider), greaterThan(0));
      expect(find.byKey(const ValueKey('open-equalizer')), findsNothing);
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('open-queue'))).dy,
        greaterThanOrEqualTo(tester.getBottomRight(slider).dy),
      );
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('open-queue'))).dx,
        lessThan(
          tester.getTopLeft(find.byKey(const ValueKey('player-favorite'))).dx,
        ),
      );
      final semantics = tester.ensureSemantics();
      try {
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        expect(
          tester
              .getSize(find.byKey(const ValueKey('minimize-player')))
              .shortestSide,
          greaterThanOrEqualTo(48),
        );
        await tapVisible(tester, find.byKey(const ValueKey('player-more')));
        expect(find.byKey(const ValueKey('option-equalizer')), findsOneWidget);
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'queue drag handles and accessible actions retain duplicate occurrence identity',
    (tester) async {
      final container = await mountInterface(tester);
      final controller = container.read(playbackProvider.notifier);
      controller.open(
        [sampleTracks.first, sampleTracks.first, sampleTracks[1]],
        sampleTracks.first,
        selectedIndex: 1,
      );
      await tester.pumpAndSettle();
      controller.togglePlay();
      controller.seek(31);
      await tester.pumpAndSettle();
      final original = container.read(playbackProvider).entries;
      await openMiniPlayer(tester);
      await tapVisible(tester, find.byKey(const ValueKey('open-queue')));
      await dragRow(
        tester,
        find.byKey(ValueKey('queue-drag-${original.first.id}')),
        tester.getBottomLeft(
              find.byKey(ValueKey('queue-drag-${original.last.id}')),
            ) +
            const Offset(24, 16) -
            tester.getCenter(
              find.byKey(ValueKey('queue-drag-${original.first.id}')),
            ),
      );
      expect(
        container.read(playbackProvider).entries.last.id,
        original.first.id,
      );
      expect(
        container
            .read(playbackProvider)
            .entries[container.read(playbackProvider).cursor]
            .id,
        original[1].id,
      );
      expect(container.read(playbackPositionProvider), 31);
      final semantics = tester.ensureSemantics();
      try {
        await tester.pump();
        final node = tester.getSemantics(
          find.byKey(ValueKey('queue-drag-${original.first.id}')),
        );
        final action = node
            .getSemanticsData()
            .customSemanticsActionIds!
            .firstWhere(
              (id) => CustomSemanticsAction.getAction(id)?.label == 'Subir',
            );
        node.owner!.performAction(
          node.id,
          SemanticsAction.customAction,
          action,
        );
        await tester.pumpAndSettle();
        expect(
          container.read(playbackProvider).entries[1].id,
          original.first.id,
        );
        expect(container.read(playbackPositionProvider), 31);
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'playlist drag reorders songs while long press keeps the actions menu',
    (tester) async {
      final container = await mountInterface(tester);
      final library = container.read(libraryProvider.notifier);
      final id = library.createPlaylist('City break');
      library.addTracks(id, ['t1', 't3', 't5']);
      await tapVisible(tester, find.byKey(const ValueKey('nav-1')));
      await tapVisible(tester, find.text('City break'));
      final playlist = container.read(libraryProvider).playlists.first;
      final handle = find.byKey(
        ValueKey('playlist-drag-${playlist.entries.first.id}'),
      );
      await tester.scrollUntilVisible(
        handle,
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.longPress(find.byKey(ValueKey(playlist.entries.first.id)));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('option-remove')), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await dragRow(
        tester,
        handle,
        tester.getBottomLeft(
              find.byKey(ValueKey('playlist-drag-${playlist.entries.last.id}')),
            ) +
            const Offset(24, 16) -
            tester.getCenter(handle),
      );
      expect(container.read(libraryProvider).playlists.first.trackIds, [
        't3',
        't5',
        't1',
      ]);
    },
  );

  testWidgets('continue-after-album can be disabled in settings', (
    tester,
  ) async {
    final container = await mountInterface(tester);
    await tapVisible(tester, find.byKey(const ValueKey('nav-4')));
    final setting = find.byKey(const ValueKey('continue-after-album'));
    await tapVisible(tester, setting);
    expect(container.read(playbackProvider).continueAfterAlbum, isFalse);
    await tapVisible(tester, find.byKey(const ValueKey('nav-0')));
    await tapVisible(tester, find.byKey(const ValueKey('nav-4')));
    await tester.scrollUntilVisible(
      setting,
      180,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.widget<SwitchListTile>(setting).value, isFalse);
  });
  testWidgets(
    'pulling down the player body minimizes without stopping playback',
    (tester) async {
      final container = await mountInterface(tester);
      container
          .read(playbackProvider.notifier)
          .open(sampleTracks.take(2), sampleTracks.first);
      await tester.pumpAndSettle();
      await openMiniPlayer(tester);
      final playingBefore = container.read(playbackProvider).playing;
      await tester.drag(
        find.byKey(const ValueKey('player-track-title')),
        const Offset(0, 160),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PlayerScreen), findsNothing);
      expect(container.read(playbackProvider).playing, playingBefore);
      expect(find.byType(MiniPlayer), findsOneWidget);
    },
  );

  testWidgets(
    'inline search and add music remain reachable in landscape with the keyboard',
    (tester) async {
      await mountInterface(tester);
      tester.view.physicalSize = const Size(640, 320);
      await tester.pumpAndSettle();
      final field = find.byKey(const ValueKey('search-input'));
      await tapVisible(tester, field);
      tester.view.viewInsets = const FakeViewPadding(bottom: 200);
      await tester.pumpAndSettle();
      await tester.enterText(field, 'luz');
      await tester.pumpAndSettle();
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      final add = find.byKey(const ValueKey('library-add'));
      expect(tester.getBottomRight(add).dy, lessThanOrEqualTo(120));
      await tester.tap(add);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(find.byType(ImportScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
