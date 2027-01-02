import 'package:material_ui/material_ui.dart';

import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/cover_art.dart';
import '../../../shared/widgets/cover_tile.dart';

class TrackGridTile extends StatelessWidget {
  const TrackGridTile({
    super.key,
    required this.track,
    required this.onPlay,
    required this.onMore,
  });
  final Track track;
  final VoidCallback onPlay, onMore;

  @override
  Widget build(BuildContext context) => CoverTile(
    key: ValueKey('grid-track-${track.id}'),
    cover: (size) => CoverArt(track: track, size: size),
    title: track.title,
    subtitle: context.l10n.artistLabel(track.artist),
    onTap: onPlay,
    onMore: onMore,
  );
}
