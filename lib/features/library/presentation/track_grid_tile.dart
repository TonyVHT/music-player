import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/cover_art.dart';

class TrackGridTile extends StatelessWidget {
  const TrackGridTile({
    super.key,
    required this.track,
    required this.onPlay,
    required this.onMore,
  });
  final Track track;
  final VoidCallback onPlay, onMore;

  /// Keeps white text readable over a white cover (`NFR-07`).
  static const _scrim = Color(0xA6000000);

  @override
  Widget build(BuildContext context) => Material(
    key: ValueKey('grid-track-${track.id}'),
    clipBehavior: Clip.antiAlias,
    borderRadius: BorderRadius.circular(surfaceRadius),
    color: Theme.of(context).colorScheme.surfaceContainer,
    child: Stack(
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (context, constraints) =>
              CoverArt(track: track, size: constraints.maxWidth),
        ),
        InkWell(
          onTap: onPlay,
          onLongPress: onMore,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 48,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, _scrim],
                  ),
                ),
              ),
              Container(
                color: _scrim,
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.artistLabel(track.artist),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: IconButton(
            tooltip: context.l10n.more,
            style: IconButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.black.withValues(alpha: .45),
            ),
            onPressed: onMore,
            icon: const Icon(Icons.more_horiz_rounded),
          ),
        ),
      ],
    ),
  );
}
