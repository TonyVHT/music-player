import '../domain/music_source.dart';
import '../domain/track_scan_repository.dart';

/// Runs one complete scan. A failed or canceled scan changes nothing.
class LibraryScanner {
  const LibraryScanner(this._source, this._repository);
  final MusicSource _source;
  final TrackScanRepository _repository;

  /// Returns null when [isCanceled] stopped the scan before it was applied.
  Future<TrackScanSummary?> scan({
    required void Function(int foundCount) onProgress,
    required bool Function() isCanceled,
  }) async {
    await _requireAccess();
    final volumes = await _source.volumes();
    await _repository.begin();
    var foundCount = 0;
    for (final volume in volumes) {
      int? afterMediaId = 0;
      while (afterMediaId != null) {
        final page = await _source.tracks(
          volume.id,
          afterMediaId: afterMediaId,
        );
        if (isCanceled()) return null;
        await _repository.stage(volume.id, page.tracks);
        afterMediaId = page.nextAfterMediaId;
        onProgress(foundCount += page.tracks.length);
      }
    }
    // A volume ejected or reindexed meanwhile may have returned partial pages.
    final currentVolumes = {
      for (final volume in await _source.volumes()) volume.id: volume,
    };
    await _requireAccess();
    if (isCanceled()) return null;
    return _repository.commit([
      for (final volume in volumes)
        if (currentVolumes[volume.id] case final current?
            when current.indexVersion == volume.indexVersion)
          ScannedVolume(
            id: volume.id,
            indexVersion: volume.indexVersion,
            confirmsRemovals: !volume.isIndexing && !current.isIndexing,
          ),
    ]);
  }

  Future<void> _requireAccess() async {
    if (await _source.checkAccess() != MusicAccess.granted) {
      throw MusicSourceFailure.accessDenied;
    }
  }
}
