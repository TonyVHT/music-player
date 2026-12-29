import 'music_source.dart';

/// A volume whose files were all staged.
class ScannedVolume {
  const ScannedVolume({
    required this.id,
    required this.indexVersion,
    required this.confirmsRemovals,
  });
  final String id, indexVersion;

  /// Whether a stored track missing from the scan no longer exists (BR-16).
  final bool confirmsRemovals;
}

class TrackScanSummary {
  const TrackScanSummary({required this.added, required this.removed});
  final int added, removed;
}

/// Reconciles stored tracks with a scan, preserving the ID of every track that
/// is still present (BR-14).
abstract interface class TrackScanRepository {
  /// Discards what an interrupted scan left staged.
  Future<void> begin();
  Future<void> stage(String volumeId, List<DiscoveredTrack> tracks);

  /// Atomically applies the staged tracks of [volumes]. Tracks in any other
  /// volume, such as an ejected card, stay as they are.
  Future<TrackScanSummary> commit(List<ScannedVolume> volumes);
}
