import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/library/presentation/group_detail_screen.dart';
import 'package:musixflow/l10n/generated/app_localizations.dart';
import 'package:musixflow/shared/widgets/cover_tile.dart';

import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

final _l = lookupAppLocalizations(const Locale('es'));

void main() {
  Finder key(String value) => find.byKey(ValueKey(value));

  testWidgets('the grid shows albums, artists, and genres too', (tester) async {
    final container = await mountInterface(tester);
    await tapVisible(tester, key('toggle-library-layout'));

    for (final (category, isCentered) in [
      (_l.artists, true),
      (_l.genres, false),
      (_l.albums, false),
    ]) {
      await tapVisible(tester, find.text(category));
      final tiles = tester.widgetList<CoverTile>(find.byType(CoverTile));
      expect(tiles, isNotEmpty, reason: category);
      expect(tiles.map((tile) => tile.isCentered).toSet(), {isCentered});
    }

    final semantics = tester.ensureSemantics();
    final first = tester.widget<CoverTile>(find.byType(CoverTile).first);
    expect(
      tester.getSemantics(find.text(first.title).first),
      isSemantics(
        label: '${first.title}\n${first.subtitle}',
        hasTapAction: true,
        hasLongPressAction: true,
      ),
    );
    semantics.dispose();

    final album = sampleTracks.first.albumId;
    final tile = find.byKey(ValueKey(album));
    await tapVisible(
      tester,
      find.descendant(of: tile, matching: find.byTooltip(_l.more)),
    );
    await tapVisible(tester, key('option-favorite'));
    expect(container.read(libraryProvider).favoriteAlbums, {album});

    await tapVisible(tester, tile);
    expect(find.byType(GroupDetailScreen), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'the menu button leaves the whole text to the tile at ${scale}x',
      (tester) async {
        var opened = 0, menus = 0;
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: Center(
              child: SizedBox(
                width: 168,
                child: CoverTile(
                  cover: (size) => SizedBox.square(dimension: size),
                  title: 'A title as long as the tile is wide',
                  subtitle: 'An artist with a long name too',
                  onTap: () => opened++,
                  onMore: () => menus++,
                ),
              ),
            ),
          ),
        );
        final button = tester.getRect(find.byType(IconButton));
        expect(button.size, const Size.square(48));
        for (final text in [
          find.textContaining('title'),
          find.textContaining('artist'),
        ]) {
          final line = tester.getRect(text);
          expect(line.overlaps(button), isFalse);
          await tester.tapAt(line.bottomRight - const Offset(2, 2));
        }
        expect((opened, menus), (2, 0));

        await tester.tapAt(button.center);
        expect((opened, menus), (2, 1));
      },
    );
  }
}
