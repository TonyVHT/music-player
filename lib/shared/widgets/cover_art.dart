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
    : _genre = null,
      _isRound = false;

  /// Shows an artist, as the cover of [track] in a circle or a silhouette.
  const CoverArt.artist({super.key, required this.track, required this.size})
    : _genre = null,
      _isRound = true,
      cover = null;

  const CoverArt.genre(String genre, {super.key, required this.size})
    : _genre = genre,
      _isRound = false,
      track = null,
      cover = null;

  final Track? track;
  final Cover? cover;
  final String? _genre;
  final bool _isRound;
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
    final radius = BorderRadius.circular(
      _isRound
          ? size / 2
          : size < 96
          ? 12
          : surfaceRadius,
    );
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: radius,
        child: Container(
          width: size,
          height: size,
          // Separates a cover from a page of the same color.
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: Theme.of(context).colorScheme.onSurface
                  .withValues(alpha: .08),
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_isRound)
                ColoredBox(
                  color: resolved.color,
                  child: Icon(
                    Icons.person_rounded,
                    size: size * .5,
                    color: Theme.of(context).colorScheme.onSurface
                        .withValues(alpha: .5),
                  ),
                )
              else
                DesignedCoverArt(
                  design: resolved.design,
                  color: resolved.color,
                ),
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
