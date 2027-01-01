import '../../../core/audio/audio_probe.dart';
import '../domain/music_source.dart';
import '../domain/track_scan_repository.dart';

/// Runs one complete scan. A failed or canceled scan changes nothing.
class LibraryScanner {
  const LibraryScanner(this._source, this._repository, this._probes);
  final MusicSource _source;
  final TrackScanRepository _repository;

  /// Each one reads a different file at the same time.
  final List<AudioProbe> _probes;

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
        final formats = {
          ...await _repository.knownFormats(volume.id, page.tracks),
        };
        onProgress(foundCount += formats.length);
        final pending = [
          for (final track in page.tracks)
            if (!formats.containsKey(track.filePath)) track,
        ].iterator;
        var hasFailed = false;
        Future<void> readPending(AudioProbe probe) async {
          try {
            while (!hasFailed && !isCanceled() && pending.moveNext()) {
              final track = pending.current;
              final format = await probe.probe(track.source);
              if (format == null || hasFailed || isCanceled()) continue;
              formats[track.filePath] = format;
              onProgress(++foundCount);
            }
          } catch (_) {
            hasFailed = true;
            rethrow;
          }
        }

        await Future.wait(_probes.map(readPending));
        if (isCanceled()) return null;
        await _repository.stage(volume.id, page.tracks, formats);
        afterMediaId = page.nextAfterMediaId;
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
