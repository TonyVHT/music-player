import 'dart:typed_data';

/// A square image as premultiplied RGBA, four bytes per pixel.
class ArtworkPixels {
  const ArtworkPixels(this.size, this.bytes);
  final int size;
  final Uint8List bytes;
}

/// The file could not be read now; it may have a cover.
class ArtworkUnavailable implements Exception {
  const ArtworkUnavailable();
}

/// Reads the covers of the device's audio files.
abstract interface class ArtworkSource {
  /// The cover of [track], at most [size] pixels wide, or null without one.
  /// Throws [ArtworkUnavailable] when the file cannot be read.
  Future<ArtworkPixels?> load(Uri track, {required int size});
}
