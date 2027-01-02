import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/music/track_sharer.dart';

/// Supplied by bootstrap on platforms with a share sheet for songs.
final trackSharerProvider = Provider<TrackSharer?>((ref) => null);
