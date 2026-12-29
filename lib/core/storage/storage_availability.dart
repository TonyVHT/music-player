import '../music/music_models.dart';

enum StorageMonitoringFailure implements Exception { unavailable, invalidEvent }

class StorageVolumeStatus {
  const StorageVolumeStatus({
    required this.id,
    required this.available,
    this.root,
  });
  final String id;
  final bool available;
  final Uri? root;

  bool contains(Track track) {
    final source = track.source;
    if (track.storageVolumeId?.toLowerCase() == id.toLowerCase()) return true;
    if (source == null) return false;
    if (source.scheme == 'content' &&
        source.authority == 'media' &&
        source.pathSegments.isNotEmpty &&
        source.pathSegments.first.toLowerCase() == id.toLowerCase()) {
      return true;
    }
    final directory = root;
    if (directory == null ||
        source.scheme != 'file' ||
        source.authority != directory.authority) {
      return false;
    }
    final prefix = directory
        .normalizePath()
        .pathSegments
        .where((s) => s.isNotEmpty)
        .toList();
    final path = source
        .normalizePath()
        .pathSegments
        .where((s) => s.isNotEmpty)
        .toList();
    return prefix.isNotEmpty &&
        prefix.length <= path.length &&
        Iterable<int>.generate(prefix.length)
            .every((index) => prefix[index] == path[index]);
  }
}

class StorageAvailability {
  const StorageAvailability({
    this.volumes = const {},
    this.monitoringFailed = false,
    this.hasMusicAccess = true,
  });
  final Map<String, StorageVolumeStatus> volumes;
  final bool monitoringFailed;

  /// Whether the system still lets the app read the device's music.
  final bool hasMusicAccess;

  bool isAvailable(Track track) =>
      (hasMusicAccess || track.source?.scheme != 'content') &&
      !volumes.values.any(
        (volume) => !volume.available && volume.contains(track),
      );

  StorageAvailability withVolume(StorageVolumeStatus volume) =>
      StorageAvailability(
        hasMusicAccess: hasMusicAccess,
        volumes: Map.unmodifiable({
          for (final entry in volumes.entries)
            if (entry.key != volume.id.toLowerCase() &&
                (volume.root == null ||
                    !_sameRoot(entry.value.root, volume.root)))
              entry.key: entry.value,
          volume.id.toLowerCase(): volume,
        }),
      );

  StorageAvailability failed() => StorageAvailability(
    volumes: volumes,
    monitoringFailed: true,
    hasMusicAccess: hasMusicAccess,
  );

  StorageAvailability withMusicAccess({required bool isGranted}) =>
      StorageAvailability(
        volumes: volumes,
        monitoringFailed: monitoringFailed,
        hasMusicAccess: isGranted,
      );
}

bool _sameRoot(Uri? first, Uri? second) =>
    first != null &&
    second != null &&
    first.authority == second.authority &&
    first.normalizePath().path.replaceFirst(RegExp(r'/+$'), '') ==
        second.normalizePath().path.replaceFirst(RegExp(r'/+$'), '');
