import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/artwork_provider.dart';
import '../../app/storage_availability_provider.dart';
import '../../app/theme.dart';
import '../../core/music/music_models.dart';
import 'artwork_image.dart';

/// The cover of a track, or a neutral placeholder without one.
class CoverArt extends ConsumerWidget {
  const CoverArt({super.key, required this.track, required this.size});

  /// Null for an empty collection.
  final Track? track;
  final double size;

  /// Neutral placeholder shades, so real artwork is the only color on screen.
  static const _palettes = [
    [Color(0xFF5A5A61), Color(0xFF1C1C20)],
    [Color(0xFF3E3E44), Color(0xFF141416)],
    [Color(0xFF75757C), Color(0xFF2A2A2F)],
    [Color(0xFF4B4B52), Color(0xFF202024)],
    [Color(0xFF67676E), Color(0xFF18181B)],
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = _image(context, ref);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size < 96 ? 12 : surfaceRadius),
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _Placeholder(
                colors: _palettes[(track?.art ?? 1) % _palettes.length],
                size: size,
              ),
              // Keeps the previous cover until the next one is ready.
              if (image != null)
                Image(image: image, fit: BoxFit.cover, gaplessPlayback: true),
            ],
          ),
        ),
      ),
    );
  }

  ArtworkImage? _image(BuildContext context, WidgetRef ref) {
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
      pixelSize: ArtworkImage.pixelSizeFor(
        size * MediaQuery.devicePixelRatioOf(context),
      ),
      revision: ref.watch(artworkRevisionProvider),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.colors, required this.size});
  final List<Color> colors;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors,
      ),
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          right: -size * .22,
          top: -size * .12,
          child: Container(
            width: size * .9,
            height: size * .9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: .12),
            ),
          ),
        ),
        Container(
          width: size * .67,
          height: size * .67,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black.withValues(alpha: .58),
            border: Border.all(
              color: Colors.white.withValues(alpha: .18),
              width: size * .025,
            ),
          ),
          child: Center(
            child: Container(
              width: size * .17,
              height: size * .17,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.first,
              ),
              child: Center(
                child: Container(
                  width: size * .035,
                  height: size * .035,
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
