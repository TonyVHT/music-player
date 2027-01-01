import '../../../core/audio/audio_probe.dart';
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
  const TrackScanSummary({
    required this.added,
    required this.removed,
    this.skipped = 0,
  });
  final int added, removed;

  /// New files left out because the engine cannot play them.
  final int skipped;
}

/// Reconciles stored tracks with a scan, preserving the ID of every track that
/// is still present (BR-14).
abstract interface class TrackScanRepository {
  /// Discards what an interrupted scan left staged.
  Future<void> begin();

  /// Formats found by earlier scans, by file path, for the [tracks] that have
  /// not changed since.
  Future<Map<String, AudioFormat>> knownFormats(
    String volumeId,
    List<DiscoveredTrack> tracks,
  );

  /// Takes the [formats] of the playable [tracks], by file path. Without one, a
  /// new file is skipped and a stored track keeps its references (BR-16).
  Future<void> stage(
    String volumeId,
    List<DiscoveredTrack> tracks,
    Map<String, AudioFormat> formats,
  );

  /// Atomically applies the staged tracks of [volumes]. Tracks in any other
  /// volume, such as an ejected card, stay as they are.
  Future<TrackScanSummary> commit(List<ScannedVolume> volumes);
}
