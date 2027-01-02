import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../app/artwork_provider.dart';
import '../app/storage_availability_provider.dart';
import '../app/theme.dart';
import '../core/music/music_models.dart';
import 'genre_colors.dart';
import 'widgets/artwork_image.dart';
import 'widgets/designed_cover.dart';

/// `watch` or `read`, of a widget or of a provider.
typedef ProviderReader = T Function<T>(ProviderListenable<T> provider);

/// A flat design, and the image that covers it once it is loaded.
///
/// A cover chosen by the Listener comes first, then the one in the track's
/// file, then a design in the color of its genre.
@immutable
class ResolvedCover {
  const ResolvedCover._(this.design, this.color, [this.image]);

  /// Without [cover], resolves the one of [track], whose album may have a
  /// chosen cover. [genre] stands in for a missing track. [brightness] is the
  /// one behind a default cover.
  factory ResolvedCover.of(
    ProviderReader read, {
    Track? track,
    Cover? cover,
    String? genre,
    required double physicalSize,
    required Brightness brightness,
  }) {
    final chosen =
        cover ??
        (track == null
            ? null
            : read(
                albumCoversProvider.select((covers) => covers[track.albumId]),
              ));
    if (chosen case DesignedCover(:final design, :final color)) {
      return ResolvedCover._(design, color.value);
    }
    // Albums of a known genre share its color and differ in the shape.
    final color = genreColor(genre ?? track?.genre ?? '');
    final pixelSize = ArtworkImage.pixelSizeFor(physicalSize);
    return ResolvedCover._(
      color == null || track == null
          ? CoverDesign.disc
          : CoverDesign.values[track.art % CoverDesign.values.length],
      color ?? defaultCoverColor(brightness),
      chosen is ImageCover
          ? _chosenImage(read, chosen.imageId, pixelSize)
          : _fileImage(read, track, pixelSize),
    );
  }

  final CoverDesign design;
  final Color color;

  /// Transparent if the image does not exist.
  final ImageProvider? image;

  static ImageProvider? _chosenImage(ProviderReader read, int id, int size) {
    final images = read(coverImagesProvider);
    return images == null
        ? null
        : ChosenCoverImage(images, id, pixelSize: size);
  }

  static ImageProvider? _fileImage(
    ProviderReader read,
    Track? track,
    int size,
  ) {
    final artwork = read(artworkSourceProvider);
    final source = track?.source;
    if (artwork == null || track == null || source == null) return null;
    final isAvailable = read(
      storageAvailabilityProvider.select(
        (storage) => storage.isAvailable(track),
      ),
    );
    if (!isAvailable) return null;
    return ArtworkImage(
      artwork,
      source,
      pixelSize: size,
      revision: read(artworkRevisionProvider),
    );
  }

  /// Draws the cover for the system controls, as a square PNG.
  Future<Uint8List> toPng(int size) async {
    final loaded = image == null ? null : await _load(image!);
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final area = Offset.zero & Size.square(size.toDouble());
    paintDesignedCover(canvas, area.size, design, color, isBehindText: true);
    if (loaded != null) {
      paintImage(
        canvas: canvas,
        rect: area,
        image: loaded.image,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      );
    }
    final picture = recorder.endRecording();
    try {
      final result = await picture.toImage(size, size);
      try {
        final png = await result.toByteData(format: ui.ImageByteFormat.png);
        return png!.buffer.asUint8List();
      } finally {
        result.dispose();
      }
    } finally {
      picture.dispose();
      loaded?.dispose();
    }
  }

  static Future<ImageInfo> _load(ImageProvider image) {
    final loaded = Completer<ImageInfo>();
    final stream = image.resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        stream.removeListener(listener);
        loaded.complete(info);
      },
      onError: (error, stack) {
        stream.removeListener(listener);
        loaded.completeError(error, stack);
      },
    );
    stream.addListener(listener);
    return loaded.future;
  }

  @override
  bool operator ==(Object other) =>
      other is ResolvedCover &&
      other.design == design &&
      other.color == color &&
      other.image == image;

  @override
  int get hashCode => Object.hash(design, color, image);
}
