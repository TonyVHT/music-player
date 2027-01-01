import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/collections/presentation/select_songs_screen.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';
import 'package:musixflow/features/playback/presentation/playback_widgets.dart';
import 'package:musixflow/shared/widgets/common.dart';

import '../support/interface_harness.dart';

final _tracks = [
  for (var i = 0; i < 1200; i++)
    Track(
      't$i',
      i < 3 ? 'Calma $i' : 'Song $i',
      'Artist',
      'Album',
      'Genre',
      200,
      0,
    ),
];
final _confirm = find.byKey(const ValueKey('confirm-add-songs'));
final _selectAll = find.byKey(const ValueKey('select-all'));

Future<void> _open(WidgetTester tester, ProviderContainer container) async {
  final id = container.read(libraryProvider.notifier).createPlaylist('Mix');
  openScreen(
    tester.element(find.byType(Scaffold).first),
    SelectSongsScreen(playlistId: id),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

bool? _allChecked(WidgetTester tester) =>
    tester.widget<CheckboxListTile>(_selectAll).value;

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  testWidgets('selects every result, keeping songs chosen in other searches', (
    tester,
  ) async {
    final container = await mountInterface(tester, tracks: _tracks);
    await _open(tester, container);
    expect(tester.widget<FilledButton>(_confirm).onPressed, isNull);
    expect(find.text('1.200 canciones'), findsOneWidget);

    await _tap(tester, find.byKey(const ValueKey('select-t4')));
    expect(find.text('Añadir 1 canción'), findsOneWidget);
    expect(_allChecked(tester), isNull);

    await tester.enterText(find.byType(TextField), 'calma');
    await tester.pumpAndSettle();
    expect(_allChecked(tester), isFalse);
    await _tap(tester, _selectAll);
    expect(_allChecked(tester), isTrue);
    expect(find.text('Añadir 4 canciones'), findsOneWidget);

    await _tap(tester, find.byKey(const ValueKey('select-t1')));
    expect(_allChecked(tester), isNull);
    await _tap(tester, _confirm);

    expect(container.read(libraryProvider).playlists.single.trackIds, [
      't4',
      't0',
      't2',
    ]);
  });

  testWidgets('clears only the shown results when all are selected', (
    tester,
  ) async {
    final container = await mountInterface(tester, tracks: _tracks);
    await _open(tester, container);
    await _tap(tester, _selectAll);
    expect(find.text('Añadir 1.200 canciones'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'calma');
    await tester.pumpAndSettle();
    expect(_allChecked(tester), isTrue);
    await _tap(tester, _selectAll);

    expect(_allChecked(tester), isFalse);
    expect(find.text('Añadir 1.197 canciones'), findsOneWidget);
  });

  testWidgets('choosing a song closes the keyboard covering the button', (
    tester,
  ) async {
    final container = await mountInterface(tester, tracks: _tracks);
    await _open(tester, container);
    await tester.showKeyboard(find.byType(TextField));
    expect(tester.testTextInput.isVisible, isTrue);

    await _tap(tester, find.byKey(const ValueKey('select-t0')));

    expect(tester.testTextInput.isVisible, isFalse);
  });

  for (final (size, scale, miniPlayer) in [
    (const Size(360, 760), 1.0, true),
    (const Size(320, 568), 2.0, false),
    (const Size(568, 320), 1.0, false),
  ]) {
    testWidgets('confirms from the end of the list at $size, $scale', (
      tester,
    ) async {
      final container = await mountAdaptiveInterface(
        tester,
        size: size,
        scale: scale,
        language: 'es',
        theme: ThemeMode.dark,
        tracks: _tracks,
      );
      container.read(playbackProvider.notifier).open(_tracks, _tracks.first);
      await tester.pumpAndSettle();
      await _open(tester, container);
      expect(
        find.byType(MiniPlayer),
        miniPlayer ? findsOneWidget : findsNothing,
      );
      final list = tester.state<ScrollableState>(
        find
            .descendant(
              of: find.byType(ReadingList),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(list.position.viewportDimension, greaterThan(120));
      // Lazy rows refine the extent as they are laid out.
      for (var i = 0; i < 4; i++) {
        list.position.jumpTo(list.position.maxScrollExtent);
        await tester.pumpAndSettle();
      }

      await _tap(tester, find.byKey(const ValueKey('select-t1199')));
      await _tap(tester, _confirm);

      expect(container.read(libraryProvider).playlists.single.trackIds, [
        't1199',
      ]);
      expect(tester.takeException(), isNull);
    });
  }
}
