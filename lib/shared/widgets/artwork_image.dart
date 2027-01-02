import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../../app/error_reporting.dart';
import '../../core/artwork/artwork_source.dart';
import '../../features/library/domain/cover_images.dart';

/// Shows a track's cover through Flutter's image cache.
///
/// A track without a cover yields a transparent pixel, so the cache also
/// remembers that and the file is not read again.
@immutable
class ArtworkImage extends ImageProvider<ArtworkImage> {
  const ArtworkImage(
    this.artwork,
    this.source, {
    required this.pixelSize,
    required this.revision,
  });
  final ArtworkSource artwork;

  /// The address of the audio file.
  final Uri source;
  final int pixelSize, revision;

  /// Rounds up to a few sizes, so similar widgets share one cached image.
  static int pixelSizeFor(double physicalSize) => _pixelSizes.firstWhere(
    (size) => size >= physicalSize,
    orElse: () => _pixelSizes.last,
  );
  static const _pixelSizes = [160, 320, 640, 1080];

  @override
  Future<ArtworkImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    ArtworkImage key,
    ImageDecoderCallback decode,
  ) => _completeWith(_load());

  Future<ImageInfo> _load() async {
    ArtworkPixels? cover;
    try {
      cover = await artwork.load(source, size: pixelSize);
    } on ArtworkUnavailable {
      // Tried again the next time a widget needs it.
      PaintingBinding.instance.imageCache.evict(this);
    }
    return _decode(cover ?? _transparent);
  }

  @override
  bool operator ==(Object other) =>
      other is ArtworkImage &&
      identical(other.artwork, artwork) &&
      other.source == source &&
      other.pixelSize == pixelSize &&
      other.revision == revision;

  @override
  int get hashCode => Object.hash(artwork, source, pixelSize, revision);
}

/// Shows an image chosen by the Listener. A stored image never changes.
@immutable
class ChosenCoverImage extends ImageProvider<ChosenCoverImage> {
  const ChosenCoverImage(this.images, this.id, {required this.pixelSize});
  final CoverImageRepository images;
  final int id, pixelSize;

  @override
  Future<ChosenCoverImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    ChosenCoverImage key,
    ImageDecoderCallback decode,
  ) => _completeWith(_load());

  Future<ImageInfo> _load() async {
    try {
      final jpeg = await images.load(id);
      if (jpeg != null) {
        final codec = await ui.instantiateImageCodecFromBuffer(
          await ui.ImmutableBuffer.fromUint8List(jpeg),
          targetWidth: pixelSize,
          allowUpscaling: false,
        );
        try {
          return ImageInfo(image: (await codec.getNextFrame()).image);
        } finally {
          codec.dispose();
        }
      }
    } catch (error, stack) {
      reportError(error, stack, 'while reading a chosen cover');
      PaintingBinding.instance.imageCache.evict(this);
    }
    return _decode(_transparent);
  }

  @override
  bool operator ==(Object other) =>
      other is ChosenCoverImage &&
      identical(other.images, images) &&
      other.id == id &&
      other.pixelSize == pixelSize;

  @override
  int get hashCode => Object.hash(images, id, pixelSize);
}

/// Flutter discards an image that nothing shows, and then fails when it finishes
/// loading. This keeps it until then.
ImageStreamCompleter _completeWith(Future<ImageInfo> image) {
  final completer = OneFrameImageStreamCompleter(image);
  final handle = completer.keepAlive();
  void release() => handle.dispose();
  image.then((_) => release(), onError: (Object _) => release()).ignore();
  return completer;
}

/// Stands for a cover that does not exist and shows what is behind it.
final _transparent = ArtworkPixels(1, Uint8List(4));

Future<ImageInfo> _decode(ArtworkPixels pixels) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(pixels.bytes);
  final descriptor = ui.ImageDescriptor.raw(
    buffer,
    width: pixels.size,
    height: pixels.size,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  final codec = await descriptor.instantiateCodec();
  try {
    return ImageInfo(image: (await codec.getNextFrame()).image);
  } finally {
    codec.dispose();
    descriptor.dispose();
    buffer.dispose();
  }
}
