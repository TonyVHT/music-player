import 'dart:convert';

import '../../../../core/audio/audio_probe.dart';
import '../../../../core/database/app_database.dart';
import '../../domain/music_source.dart';
import '../../domain/track_scan_repository.dart';

class DriftTrackScanRepository implements TrackScanRepository {
  const DriftTrackScanRepository(this._database);
  final AppDatabase _database;

  @override
  Future<void> begin() => _database.clearScannedTracks();

  @override
  Future<Map<String, AudioFormat>> knownFormats(
    String volumeId,
    List<DiscoveredTrack> tracks,
  ) async {
    final rows = await _database
        .knownFormats(
          jsonEncode([
            for (final track in tracks) [track.filePath, track.revision],
          ]),
          volumeId,
        )
        .get();
    return {
      for (final row in rows)
        row.filePath!: AudioFormat(
          codec: row.codec!,
          container: row.container!,
        ),
    };
  }

  @override
  Future<void> stage(
    String volumeId,
    List<DiscoveredTrack> tracks,
    Map<String, AudioFormat> formats,
  ) => _database.insertScannedTracks(
    volumeId,
    jsonEncode([
      for (final track in tracks)
        [
          track.mediaId,
          track.source.toString(),
          track.filePath,
          track.title,
          track.artist,
          track.album,
          track.albumArtist,
          track.genre,
          track.seconds,
          track.trackNumber,
          track.art,
          track.addedAtSeconds,
          track.revision,
          formats[track.filePath]?.codec,
          formats[track.filePath]?.container,
        ],
    ]),
  );

  @override
  Future<TrackScanSummary> commit(
    List<ScannedVolume> volumes,
  ) => _database.transaction(() async {
    var removed = 0;
    final appliedVolumeIds = <String>[];
    for (final volume in volumes) {
      final storedVersion = await _database
          .mediaVolumeVersion(volume.id)
          .getSingleOrNull();
      final isRebuilt =
          storedVersion != null && storedVersion != volume.indexVersion;
      // Until a rebuilt index is complete, a stored track cannot be told
      // apart from a deleted one, so the whole volume waits.
      if (isRebuilt && !volume.confirmsRemovals) continue;
      appliedVolumeIds.add(volume.id);
      if (isRebuilt) {
        await _database.matchScannedTracksByFilePath(volume.id);
      } else {
        await _database.matchScannedTracksByMediaId(volume.id);
      }
      if (volume.confirmsRemovals) {
        removed += await _database.deleteUnmatchedTracks(volume.id);
      }
      if (isRebuilt) await _database.releaseMediaIds(volume.id);
      await _database.updateMatchedTracks(volume.id);
      await _database.upsertMediaVolume(volume.id, volume.indexVersion);
    }
    final volumeIds = jsonEncode(appliedVolumeIds);
    final added = await _database.newTrackCount(volumeIds).getSingle();
    final skipped = await _database.skippedTrackCount(volumeIds).getSingle();
    await _database.insertNewTracks(volumeIds);
    await _database.clearScannedTracks();
    return TrackScanSummary(added: added, removed: removed, skipped: skipped);
  });
}
