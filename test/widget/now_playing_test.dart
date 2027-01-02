import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/app/artwork_provider.dart';
import 'package:musixflow/app/now_playing.dart';
import 'package:musixflow/app/preferences.dart';
import 'package:musixflow/app/theme.dart';
import 'package:musixflow/core/music/music_models.dart';
import 'package:musixflow/features/library/application/library_controller.dart';
import 'package:musixflow/features/playback/application/playback_session_controller.dart';
import 'package:musixflow/shared/widgets/designed_cover.dart';

import '../support/fake_artwork_source.dart';
import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final first = sampleTracks[0], second = sampleTracks[1];
  late InterfaceAudioEngine engine;
  late FakeArtworkSource artwork;
  late ProviderContainer container;
  late PlaybackSessionController playback;

  setUp(() {
    engine = InterfaceAudioEngine();
    artwork = FakeArtworkSource({first.source!: 0xFF0000});
    container = interfaceContainer(
      engine: engine,
      overrides: [artworkSourceProvider.overrideWithValue(artwork)],
    )..listen(nowPlayingProvider, (_, _) {});
    playback = container.read(playbackProvider.notifier);
    addTearDown(container.dispose);
    addTearDown(imageCache.clear);
  });

  /// Covers are drawn by the engine, outside the event queue of the test.
  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 150));

  Future<Color> colorAt(Uint8List png, {required bool center}) async {
    final codec = await ui.instantiateImageCodec(png);
    final image = (await codec.getNextFrame()).image;
    final pixels = (await image.toByteData())!;
    final offset = center
        ? 4 * (image.width * (image.height ~/ 2) + image.width ~/ 2)
        : 0;
    return Color.fromARGB(
      255,
      pixels.getUint8(offset),
      pixels.getUint8(offset + 1),
      pixels.getUint8(offset + 2),
    );
  }

  Future<Color> centerOf(Uint8List png) => colorAt(png, center: true);
  Future<Color> cornerOf(Uint8List png) => colorAt(png, center: false);

  test('nothing is shown before a track opens', () async {
    playback.enqueue(first);
    await settle();
    expect(engine.shown, isEmpty);
  });

  test('the first track is shown at once and then with its cover', () async {
    playback.open([first, second], first);
    await container.pump();
    await pumpEventQueue(times: 1);
    expect(engine.shown.single?.title, first.title);
    expect(engine.shown.single?.artwork, isNull);

    await settle();
    final shown = engine.shown.last!;
    expect((shown.artist, shown.album), (first.artist, first.album));
    expect(shown.hasNext, isTrue);
    expect(
      await centerOf(shown.artwork!),
      isSameColorAs(const Color(0xFFFF0000)),
    );
  });

  test(
    'a queue emptied and filled again shows nothing until it plays',
    () async {
      playback.open([first], first);
      await settle();
      playback.clear();
      playback.enqueue(second);
      await settle();
      expect(engine.shown.last, isNull);

      playback.togglePlay();
      await settle();
      expect(engine.shown.last?.title, second.title);
    },
  );

  test('a title never appears with the cover of another track', () async {
    playback.open([first, second], first);
    await settle();
    final firstCover = engine.shown.last!.artwork;

    playback.skip(1);
    await settle();
    final later = engine.shown.where((shown) => shown!.title == second.title);
    expect(later, isNotEmpty);
    for (final shown in later) {
      expect(shown!.artwork, isNot(same(firstCover)));
      expect(shown.hasNext, isFalse);
    }
  });

  test('a cover chosen for the album replaces the one in the file', () async {
    playback.open([first], first);
    await settle();
    container
        .read(libraryProvider.notifier)
        .setAlbumCover(
          first.albumId,
          const DesignedCover(CoverDesign.bars, CoverColor.teal),
        );
    await settle();

    expect(
      await centerOf(engine.shown.last!.artwork!),
      isSameColorAs(CoverColor.teal.value),
    );
  });

  test('the default cover stays dark behind the white system text', () async {
    final plain = Track('x', 'X', '', '', '', 60, 0, source: second.source);
    final container = interfaceContainer(engine: engine, tracks: [plain])
      ..listen(nowPlayingProvider, (_, _) {});
    addTearDown(container.dispose);
    container.read(preferencesProvider.notifier).setTheme(ThemeMode.light);
    container.read(playbackProvider.notifier).open([plain], plain);
    await settle();
    expect(
      await cornerOf(engine.shown.last!.artwork!),
      isSameColorAs(defaultCoverColor(Brightness.dark)),
    );
  });

  test('a missing artist has the label of the app in its language', () async {
    final platform = TestWidgetsFlutterBinding.instance.platformDispatcher;
    addTearDown(platform.clearLocalesTestValue);
    platform.localesTestValue = const [Locale('en', 'US')];
    final untagged = Track('x', 'X', '', '', '', 60, 0, source: second.source);
    final container = interfaceContainer(engine: engine, tracks: [untagged])
      ..listen(nowPlayingProvider, (_, _) {});
    addTearDown(container.dispose);
    container.read(playbackProvider.notifier).open([untagged], untagged);
    await settle();
    expect(engine.shown.last!.artist, 'Unknown artist');
    expect(engine.shown.last!.album, isEmpty);

    platform.localesTestValue = const [Locale('fr'), Locale('es', 'MX')];
    await settle();
    expect(engine.shown.last!.artist, 'Artista desconocido');

    container.read(preferencesProvider.notifier).setLanguage('en');
    await settle();
    expect(engine.shown.last!.artist, 'Unknown artist');
  });

  test('clearing the queue removes the controls', () async {
    playback.open([first], first);
    await settle();
    playback.clear();
    await settle();
    expect(engine.shown.last, isNull);
  });

  test('a queue opened after clearing starts without the old cover', () async {
    playback.open([first], first);
    await settle();
    final oldCover = engine.shown.last!.artwork;
    playback.clear();
    await settle();
    final cleared = engine.shown.length;

    playback.open([second], second);
    await settle();
    final later = engine.shown.skip(cleared).toList();
    expect(later.first?.title, second.title);
    expect(later.first?.artwork, isNull);
    expect(later.last?.artwork, isNot(anyOf(isNull, same(oldCover))));
  });
}
