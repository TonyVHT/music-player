import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/artwork/artwork_source.dart';
import '../core/music/music_models.dart';
import '../features/library/application/library_controller.dart';
import '../features/library/domain/cover_images.dart';
import 'persistence.dart';

/// Supplied by bootstrap. Without a source, covers are placeholders.
final artworkSourceProvider = Provider<ArtworkSource?>((ref) => null);

/// Changes when covers read earlier may be outdated.
final artworkRevisionProvider = NotifierProvider<ArtworkRevision, int>(
  ArtworkRevision.new,
);

class ArtworkRevision extends Notifier<int> {
  @override
  int build() => 0;

  void advance() => state++;
}

final coverImagesProvider = Provider<CoverImageRepository?>(
  (ref) => ref.watch(repositoriesProvider)?.coverImages,
);

/// Covers chosen by the Listener. Their songs show them too.
final albumCoversProvider = Provider<Map<AlbumId, Cover>>(
  (ref) => ref.watch(visibleLibraryProvider.select((s) => s.albumCovers)),
);
