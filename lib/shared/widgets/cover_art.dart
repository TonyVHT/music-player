import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/artwork_provider.dart';
import '../../app/storage_availability_provider.dart';
import '../../app/theme.dart';
import '../../core/music/music_models.dart';
import '../genre_colors.dart';
import 'artwork_image.dart';
import 'designed_cover.dart';

/// A cover chosen by the Listener, else the one in the track's file, else a
/// flat design in the color of its genre.
class CoverArt extends ConsumerWidget {
  /// Without [cover], shows the one of [track], whose album may have a chosen
  /// cover. Without either, as in an empty playlist, shows the default.
  const CoverArt({super.key, this.track, this.cover, required this.size})
    : _genre = null;

  const CoverArt.genre(String genre, {super.key, required this.size})
    : _genre = genre,
      track = null,
      cover = null;

  final Track? track;
  final Cover? cover;
  final String? _genre;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = cover ?? _albumCover(ref);
    final image = switch (chosen) {
      DesignedCover() => null,
      ImageCover(:final imageId) => _chosenImage(context, ref, imageId),
      null => _fileImage(context, ref),
    };
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size < 96 ? 12 : surfaceRadius),
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (chosen case DesignedCover(:final design, :final color))
                DesignedCoverArt(design: design, color: color.value)
              else
                _placeholder(),
              // Keeps the previous cover until the next one is ready.
              if (image != null)
                Image(image: image, fit: BoxFit.cover, gaplessPlayback: true),
            ],
          ),
        ),
      ),
    );
  }

  /// Albums of a known genre share its color and differ in the shape.
  Widget _placeholder() {
    final color = genreColor(_genre ?? track?.genre ?? '');
    return DesignedCoverArt(
      design: color == null || track == null
          ? CoverDesign.disc
          : CoverDesign.values[track!.art % CoverDesign.values.length],
      color: color ?? CoverColor.gray.value,
    );
  }

  Cover? _albumCover(WidgetRef ref) {
    final track = this.track;
    if (track == null) return null;
    return ref.watch(
      albumCoversProvider.select(
        (covers) => covers.isEmpty ? null : covers[track.albumId],
      ),
    );
  }

  ImageProvider? _chosenImage(BuildContext context, WidgetRef ref, int id) {
    final images = ref.watch(coverImagesProvider);
    return images == null
        ? null
        : ChosenCoverImage(images, id, pixelSize: _pixelSize(context));
  }

  ImageProvider? _fileImage(BuildContext context, WidgetRef ref) {
    final artwork = ref.watch(artworkSourceProvider);
    final track = this.track;
    final source = track?.source;
    if (artwork == null || track == null || source == null) return null;
    final isAvailable = ref.watch(
      storageAvailabilityProvider.select(
        (storage) => storage.isAvailable(track),
      ),
    );
    if (!isAvailable) return null;
    return ArtworkImage(
      artwork,
      source,
      pixelSize: _pixelSize(context),
      revision: ref.watch(artworkRevisionProvider),
    );
  }

  int _pixelSize(BuildContext context) =>
      ArtworkImage.pixelSizeFor(size * MediaQuery.devicePixelRatioOf(context));
}
