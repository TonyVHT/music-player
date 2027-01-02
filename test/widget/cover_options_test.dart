import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/app/artwork_provider.dart';
import 'package:musixflow/app/persistence.dart';
import 'package:musixflow/app/theme.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/library/application/cover_chooser.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/library/domain/cover_images.dart';
import 'package:musixflow/l10n/generated/app_localizations.dart';
import 'package:musixflow/shared/genre_colors.dart';
import 'package:musixflow/shared/widgets/artwork_image.dart';
import 'package:musixflow/shared/widgets/cover_art.dart';
import 'package:musixflow/shared/widgets/designed_cover.dart';

import '../support/fake_cover_images.dart';
import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

final _l = lookupAppLocalizations(const Locale('es'));

void main() {
  Finder key(String value) => find.byKey(ValueKey(value));
  final album = sampleTracks.first.albumId;

  /// The design drawn by the largest cover on screen.
  DesignedCoverArt header(WidgetTester tester) => tester
      .widgetList<DesignedCoverArt>(find.byType(DesignedCoverArt))
      .reduce(
        (first, second) =>
            tester.getSize(find.byWidget(second)).width >
                tester.getSize(find.byWidget(first)).width
            ? second
            : first,
      );

  Future<void> openAlbum(WidgetTester tester) async {
    await tapVisible(tester, find.text(_l.albums));
    await tapVisible(tester, find.byKey(ValueKey(album)));
  }

  testWidgets('an album takes a design, shown by its songs too', (
    tester,
  ) async {
    final container = await mountInterface(tester);
    await openAlbum(tester);
    expect(header(tester).color, genreColor('Indie'));

    await tapVisible(tester, key('change-cover'));
    expect(find.text(_l.chooseCoverImage), findsNothing);
    expect(find.text(_l.removeCover), findsNothing);
    await tapVisible(tester, find.text(_l.chooseCoverDesign));
    await tapVisible(tester, key('cover-design-bars'));
    await tapVisible(tester, key('cover-color-teal'));
    await tapVisible(tester, key('save-cover'));

    const chosen = DesignedCover(CoverDesign.bars, CoverColor.teal);
    expect(container.read(libraryProvider).albumCovers, {album: chosen});
    expect(header(tester).design, CoverDesign.bars);
    expect(header(tester).color, CoverColor.teal.value);
    final songs = sampleTracks.where((track) => track.albumId == album);
    expect(
      tester
          .widgetList<DesignedCoverArt>(find.byType(DesignedCoverArt))
          .where((cover) => cover.design == CoverDesign.bars),
      hasLength(songs.length + 1),
    );

    await tapVisible(tester, key('change-cover'));
    await tapVisible(tester, find.text(_l.removeCover));
    expect(container.read(libraryProvider).albumCovers, isEmpty);
    expect(header(tester).color, genreColor('Indie'));
  });

  testWidgets('an album removed by a scan takes no cover or favorite', (
    tester,
  ) async {
    final container = await mountInterface(tester);
    await openAlbum(tester);
    await tapVisible(tester, key('change-cover'));
    await tapVisible(tester, find.text(_l.chooseCoverDesign));

    final library = container.read(libraryProvider.notifier)
      ..replaceTracks([
        for (final track in sampleTracks)
          if (track.albumId != album) track,
      ]);
    await tester.pumpAndSettle();
    await tapVisible(tester, key('save-cover'));
    library.toggleAlbumFavorite(album);

    expect(container.read(libraryProvider).albumCovers, isEmpty);
    expect(container.read(libraryProvider).favoriteAlbums, isEmpty);
    expect(key('change-cover'), findsNothing);
    expect(find.byTooltip(_l.addFavorite), findsNothing);
  });

  testWidgets('designs and colors can be chosen with the keyboard', (
    tester,
  ) async {
    final container = await mountInterface(tester);
    await openAlbum(tester);
    await tapVisible(tester, key('change-cover'));
    await tapVisible(tester, find.text(_l.chooseCoverDesign));

    String? focused() {
      String? name;
      FocusManager.instance.primaryFocus?.context?.visitAncestorElements((
        element,
      ) {
        if (element.widget.key case ValueKey<String>(:final value)) {
          name = value;
        }
        return name == null;
      });
      return name;
    }

    Future<void> tabTo(String name) async {
      for (var presses = 0; focused() != name; presses++) {
        expect(presses, lessThan(40), reason: name);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
    }

    for (final name in [
      for (final design in CoverDesign.values) 'cover-design-${design.name}',
      for (final color in CoverColor.values) 'cover-color-${color.name}',
    ]) {
      await tabTo(name);
    }
    await tabTo('cover-design-dots');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tabTo('cover-color-green');
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tabTo('save-cover');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(container.read(libraryProvider).albumCovers, {
      album: const DesignedCover(CoverDesign.dots, CoverColor.green),
    });
  });

  testWidgets('each choice is one labeled button for screen readers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await mountInterface(tester);
    await openAlbum(tester);
    await tapVisible(tester, key('change-cover'));
    await tapVisible(tester, find.text(_l.chooseCoverDesign));

    expect(
      tester.getSemantics(key('cover-design-disc')),
      isSemantics(
        label: _l.coverDesignName('disc'),
        isButton: true,
        isSelected: true,
        isFocusable: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('images are not offered when the library could not be opened', (
    tester,
  ) async {
    final images = FakeCoverImages();
    await mountInterface(
      tester,
      overrides: [
        coverImagesProvider.overrideWithValue(images),
        coverPickerProvider.overrideWithValue(images),
        persistenceProvider.overrideWith(
          () => FixedPersistence(PersistenceStatus.loadFailed),
        ),
      ],
    );
    await openAlbum(tester);
    await tapVisible(tester, key('change-cover'));
    expect(find.text(_l.chooseCoverDesign), findsOneWidget);
    expect(find.text(_l.chooseCoverImage), findsNothing);
  });

  testWidgets('a playlist takes an image of the Listener', (tester) async {
    final images = FakeCoverImages()
      ..picked = await tester.runAsync(() => encodedImage(Colors.red));
    final container = await mountInterface(
      tester,
      overrides: [
        coverImagesProvider.overrideWithValue(images),
        coverPickerProvider.overrideWithValue(images),
      ],
    );
    final id = container.read(libraryProvider.notifier).createPlaylist('Mix');
    Playlist playlist() => container.read(libraryProvider).playlists.single;
    await tapVisible(tester, find.text(_l.playlists));
    await tapVisible(tester, key('playlist-$id'));

    Future<void> chooseImage() async {
      await tapVisible(tester, find.byTooltip(_l.more).first);
      await tapVisible(tester, find.text(_l.changeCover));
      await tapVisible(tester, find.text(_l.chooseCoverImage));
      // Images are decoded outside the test's fake time.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }

    await chooseImage();
    expect(playlist().cover, const ImageCover(1));
    expect(
      tester
          .widgetList<Image>(find.byType(Image))
          .map((image) => image.image)
          .whereType<ChosenCoverImage>()
          .map((image) => image.id),
      contains(1),
    );

    images.picked = null;
    await chooseImage();
    expect(playlist().cover, const ImageCover(1));

    images.hasFailed = true;
    await chooseImage();
    expect(tester.takeException(), isA<CoverImageFailure>());
    expect(find.text(_l.coverImageFailed), findsOneWidget);
    expect(playlist().cover, const ImageCover(1));

    images
      ..hasFailed = false
      ..isFull = true
      ..picked = images.stored.single;
    await chooseImage();
    expect(tester.takeException(), isNotNull);
    expect(find.text(_l.storageSaveFailed), findsOneWidget);
    expect(playlist().cover, const ImageCover(1));
  });

  testWidgets('genres show their color and unknown ones the default', (
    tester,
  ) async {
    await mountInterface(
      tester,
      tracks: const [
        Track('1', 'A', 'Artist', 'One', 'Jazz', 60, 3),
        Track('2', 'B', 'Artist', 'Two', 'Nightcore', 60, 4),
      ],
    );
    await tapVisible(tester, find.text(_l.genres));

    final covers = tester
        .widgetList<CoverArt>(find.byType(CoverArt))
        .where((cover) => cover.size == 48);
    final drawn = [
      for (final cover in covers)
        tester.widget<DesignedCoverArt>(
          find.descendant(
            of: find.byWidget(cover),
            matching: find.byType(DesignedCoverArt),
          ),
        ),
    ];
    expect(drawn.map((cover) => (cover.design, cover.color)), [
      (CoverDesign.disc, genreColor('Jazz')),
      (CoverDesign.disc, defaultCoverColor(Brightness.dark)),
    ]);
  });

  for (final size in const [Size(320, 640), Size(568, 320)]) {
    testWidgets('the design sheet fits $size at 200%', (tester) async {
      await mountAdaptiveInterface(
        tester,
        size: size,
        scale: 2,
        language: 'es',
        theme: ThemeMode.light,
        tracks: sampleTracks,
      );
      await openAlbum(tester);
      await tapVisible(tester, key('change-cover'));
      await tapVisible(tester, find.text(_l.chooseCoverDesign));
      await tapVisible(tester, key('cover-color-pink'));
      await tapVisible(tester, key('save-cover'));
      expect(header(tester).color, CoverColor.pink.value);
      expect(tester.takeException(), isNull);
    });
  }
}
