import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/artwork/artwork_source.dart';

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
