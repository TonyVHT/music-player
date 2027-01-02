import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/music/music_models.dart';
import '../resolved_cover.dart';
import 'designed_cover.dart';

/// Shows a [ResolvedCover].
class CoverArt extends ConsumerWidget {
  /// Without [cover], shows the one of [track]. Without either, as in an empty
  /// playlist, shows the default.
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
    final resolved = ResolvedCover.of(
      ref.watch,
      track: track,
      cover: cover,
      genre: _genre,
      physicalSize: size * MediaQuery.devicePixelRatioOf(context),
      brightness: Theme.of(context).brightness,
    );
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size < 96 ? 12 : surfaceRadius),
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              DesignedCoverArt(design: resolved.design, color: resolved.color),
              // Keeps the previous cover until the next one is ready.
              if (resolved.image case final image?)
                Image(image: image, fit: BoxFit.cover, gaplessPlayback: true),
            ],
          ),
        ),
      ),
    );
  }
}
