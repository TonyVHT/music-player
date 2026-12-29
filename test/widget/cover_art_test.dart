import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/app/artwork_provider.dart';
import 'package:musixflow/app/storage_availability_provider.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/library/presentation/track_grid_tile.dart';
import 'package:musixflow/l10n/generated/app_localizations.dart';
import 'package:musixflow/shared/widgets/artwork_image.dart';
import 'package:musixflow/shared/widgets/cover_art.dart';

import '../support/fake_artwork_source.dart';
import '../support/fake_cover_images.dart';

Track _track(int id) => Track(
  '$id',
  'Song $id',
  'Artist',
  'Album',
  '',
  60,
  0,
  source: Uri.parse('content://media/external_primary/audio/media/$id'),
);

void main() {
  final red = _track(1), blue = _track(2), plain = _track(3);
  late FakeArtworkSource artwork;
  late ProviderContainer container;
  setUp(() {
    artwork = FakeArtworkSource({
      red.source!: 0xFF0000,
      blue.source!: 0x0000FF,
    });
    container = ProviderContainer(
      overrides: [artworkSourceProvider.overrideWithValue(artwork)],
    );
    addTearDown(container.dispose);
    addTearDown(imageCache.clear);
  });

  final boundary = GlobalKey();
  Future<void> show(WidgetTester tester, Widget child) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Center(
            child: RepaintBoundary(key: boundary, child: child),
          ),
        ),
      ),
    );
  }

  /// Images are decoded outside the test's fake time.
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }

  /// The color painted at a fraction of the width and height.
  Future<Color> colorAt(WidgetTester tester, double x, double y) async {
    final color = await tester.runAsync(() async {
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await render.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      final offset =
          4 *
          ((image.height * y).floor() * image.width +
              (image.width * x).floor());
      final color = Color(bytes!.getUint32(offset) >> 8 | 0xFF000000);
      image.dispose();
      return color;
    });
    return color!;
  }

  Widget cover(Track? track, {double size = 48}) =>
      CoverArt(track: track, size: size);

  testWidgets('covers replace the placeholder, which stays without one', (
    tester,
  ) async {
    await show(tester, cover(plain));
    await settle(tester);
    final placeholder = await colorAt(tester, .5, .1);

    await show(tester, cover(red));
    await settle(tester);
    expect(await colorAt(tester, .5, .1), const Color(0xFFFF0000));

    // The previous cover must not remain on a track that has none.
    await show(tester, cover(plain));
    await settle(tester);
    expect(await colorAt(tester, .5, .1), placeholder);

    await show(tester, cover(null));
    await settle(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('each file is read once per size, with or without a cover', (
    tester,
  ) async {
    for (var visit = 0; visit < 3; visit++) {
      await show(tester, Row(children: [cover(red), cover(plain, size: 40)]));
      await settle(tester);
      await show(tester, const SizedBox());
    }
    expect(artwork.requests, [
      (track: red.source!, size: 160),
      (track: plain.source!, size: 160),
    ]);
  });

  testWidgets('a chosen image replaces the covers of the album', (
    tester,
  ) async {
    final images = FakeCoverImages();
    final id = await tester.runAsync(
      () async => images.add(await encodedImage(const Color(0xFF00FF00))),
    );
    container = ProviderContainer(
      overrides: [
        artworkSourceProvider.overrideWithValue(artwork),
        coverImagesProvider.overrideWithValue(images),
        libraryTracksProvider.overrideWithValue([red]),
      ],
    );
    addTearDown(container.dispose);
    final library = container.read(libraryProvider.notifier)
      ..setAlbumCover(red.albumId, ImageCover(id!));
    await show(tester, cover(red));
    await settle(tester);
    expect(await colorAt(tester, .5, .1), const Color(0xFF00FF00));
    expect(artwork.requests, isEmpty);

    library.setAlbumCover(red.albumId, null);
    await tester.pump();
    await settle(tester);
    expect(await colorAt(tester, .5, .1), const Color(0xFFFF0000));
  });

  testWidgets('an image that is damaged or gone shows the placeholder', (
    tester,
  ) async {
    final images = FakeCoverImages();
    await images.add(Uint8List(3));
    container = ProviderContainer(
      overrides: [coverImagesProvider.overrideWithValue(images)],
    );
    addTearDown(container.dispose);
    await show(tester, cover(null));
    final placeholder = await colorAt(tester, .5, .1);

    for (final (id, hasError) in [(1, true), (2, false)]) {
      await show(tester, CoverArt(cover: ImageCover(id), size: 48));
      await settle(tester);
      expect(tester.takeException(), hasError ? isNotNull : isNull);
      expect(await colorAt(tester, .5, .1), placeholder);
    }
  });

  test('requested sizes cover the widget up to the largest one', () {
    expect(
      [120.0, 160.0, 161.0, 600.0, 4000.0].map(ArtworkImage.pixelSizeFor),
      [160, 160, 320, 640, 1080],
    );
  });

  testWidgets('a scan reads covers again', (tester) async {
    await show(tester, cover(red));
    await settle(tester);

    artwork.colors[red.source!] = 0x00FF00;
    container.read(artworkRevisionProvider.notifier).advance();
    await tester.pump();
    expect(await colorAt(tester, .5, .1), const Color(0xFFFF0000));
    await settle(tester);

    expect(await colorAt(tester, .5, .1), const Color(0xFF00FF00));
  });

  testWidgets('unavailable covers are not requested and return later', (
    tester,
  ) async {
    final storage = container.read(storageAvailabilityProvider.notifier)
      ..setMusicAccess(isGranted: false);
    await show(tester, cover(red));
    await settle(tester);
    expect(artwork.requests, isEmpty);

    storage.setMusicAccess(isGranted: true);
    await tester.pump();
    await settle(tester);
    expect(await colorAt(tester, .5, .1), const Color(0xFFFF0000));
  });

  testWidgets('a file that could not be read is tried again', (tester) async {
    artwork.isUnavailable = true;
    await show(tester, cover(red));
    await settle(tester);
    expect(tester.takeException(), isNull);

    artwork.isUnavailable = false;
    await show(tester, const SizedBox());
    await show(tester, cover(red));
    await settle(tester);
    expect(await colorAt(tester, .5, .1), const Color(0xFFFF0000));
  });

  testWidgets('grid text stays readable over a white cover', (tester) async {
    artwork.colors[red.source!] = 0xFFFFFF;
    await show(
      tester,
      SizedBox.square(
        dimension: 160,
        child: TrackGridTile(track: red, onPlay: () {}, onMore: () {}),
      ),
    );
    await settle(tester);

    final title = tester.getRect(find.text(red.title));
    final tile = tester.getRect(find.byType(TrackGridTile));
    // Beside the first letter, level with the top of the title.
    final background = await colorAt(
      tester,
      (title.left - tile.left - 4) / tile.width,
      (title.top - tile.top + 1) / tile.height,
    );
    expect(1.05 / (background.computeLuminance() + .05), greaterThan(4.5));
  });
}
