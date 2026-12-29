import 'dart:typed_data';

import 'package:musixflow/core/artwork/artwork_source.dart';

/// Returns covers of a single color, by the address of their track.
class FakeArtworkSource implements ArtworkSource {
  FakeArtworkSource([Map<Uri, int>? colors]) : colors = colors ?? {};

  /// Opaque RGB values. Tracks missing here have no cover.
  final Map<Uri, int> colors;
  final requests = <({Uri track, int size})>[];
  bool isUnavailable = false;

  @override
  Future<ArtworkPixels?> load(Uri track, {required int size}) async {
    requests.add((track: track, size: size));
    if (isUnavailable) throw const ArtworkUnavailable();
    final color = colors[track];
    if (color == null) return null;
    return ArtworkPixels(
      2,
      Uint8List.fromList([
        for (var pixel = 0; pixel < 4; pixel++) ...[
          color >> 16 & 0xFF,
          color >> 8 & 0xFF,
          color & 0xFF,
          0xFF,
        ],
      ]),
    );
  }
}
