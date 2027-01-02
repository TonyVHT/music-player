import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/storage_availability_provider.dart';
import '../../../app/theme.dart';
import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/cover_art.dart';
import '../../../shared/widgets/cover_tile.dart';
import '../../playback/application/playback_session_controller.dart';

class TrackGridTile extends ConsumerWidget {
  const TrackGridTile({
    super.key,
    required this.track,
    required this.onPlay,
    required this.onMore,
  });
  final Track track;
  final VoidCallback onPlay, onMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAvailable = ref.watch(
      storageAvailabilityProvider.select(
        (storage) => storage.isAvailable(track),
      ),
    );
    final isPlaying = ref.watch(
      playbackProvider.select((s) => s.current?.id == track.id),
    );
    return CoverTile(
      key: ValueKey('grid-track-${track.id}'),
      cover: (size) => isAvailable
          ? CoverArt(track: track, size: size)
          : _UnavailableCover(size: size),
      title: track.title,
      subtitle: isAvailable
          ? context.l10n.artistLabel(track.artist)
          : context.l10n.unavailable,
      onTap: onPlay,
      onMore: onMore,
      isPlaying: isPlaying && isAvailable,
    );
  }
}

class _UnavailableCover extends StatelessWidget {
  const _UnavailableCover({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(surfaceRadius),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: SizedBox.square(
        dimension: size,
        child: Icon(
          Icons.music_off_outlined,
          size: size * .3,
          color: colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
