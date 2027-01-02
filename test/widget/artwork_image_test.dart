import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/core/artwork/artwork_source.dart';
import 'package:musixflow/shared/widgets/artwork_image.dart';

class _PendingArtwork implements ArtworkSource {
  final result = Completer<ArtworkPixels?>();

  @override
  Future<ArtworkPixels?> load(Uri track, {required int size}) => result.future;
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  for (final isAvailable in [true, false]) {
    test('a cover that loads after its song left the screen causes no error '
        '(available: $isAvailable)', () async {
      addTearDown(imageCache.clear);
      final artwork = _PendingArtwork();
      final stream = ArtworkImage(
        artwork,
        Uri.file('/music/a.flac'),
        pixelSize: 160,
        revision: 0,
      ).resolve(ImageConfiguration.empty);
      final listener = ImageStreamListener((image, _) => image.dispose());
      stream
        ..addListener(listener)
        ..removeListener(listener);

      if (isAvailable) {
        artwork.result.complete(ArtworkPixels(1, Uint8List(4)));
      } else {
        artwork.result.completeError(const ArtworkUnavailable());
      }
      // The image cache lets go of an image in the next frame.
      await Future<void>.value();
      binding
        ..handleBeginFrame(Duration.zero)
        ..handleDrawFrame();
      // An error in the meantime fails the test.
      await Future<void>.delayed(const Duration(milliseconds: 150));
    });
  }
}
