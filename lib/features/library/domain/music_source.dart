/// Permission to read the device's audio files.
enum MusicAccess {
  granted,

  /// Not granted, but the system can still ask for it.
  denied,

  /// The system no longer asks; only its settings can grant access.
  blocked,
}

enum MusicSourceFailure implements Exception { accessDenied, unavailable }

/// A mounted storage volume and the state of the system's index of it.
class MusicVolume {
  const MusicVolume({
    required this.id,
    required this.indexVersion,
    this.isIndexing = false,
  });
  final String id;

  /// Changes when the system rebuilds its index and reassigns media IDs.
  final String indexVersion;

  /// Whether files can be missing from the index because it is incomplete.
  final bool isIndexing;
}

/// An audio file reported by the device. Missing tags are empty strings.
class DiscoveredTrack {
  const DiscoveredTrack({
    required this.mediaId,
    required this.source,
    required this.filePath,
    required this.title,
    required this.artist,
    required this.album,
    required this.genre,
    required this.seconds,
    required this.art,
    required this.revision,
    this.albumArtist,
    this.trackNumber,
    this.addedAtSeconds = 0,
  });

  /// Identifies the file in its volume for as long as the index version lasts.
  final int mediaId;
  final Uri source;

  /// Relative to the volume.
  final String filePath;
  final String title, artist, album, genre;

  /// Differs once the contents of the file have changed.
  final String revision;
  final String? albumArtist;
  final int seconds, art, addedAtSeconds;
  final int? trackNumber;
}

class DiscoveredPage {
  const DiscoveredPage(this.tracks, {this.nextAfterMediaId});
  final List<DiscoveredTrack> tracks;

  /// Requests the next page; null after the last one.
  final int? nextAfterMediaId;
}

/// Reads the device's own music index. It never changes an audio file.
///
/// Reading without access or from an unmounted volume throws a
/// [MusicSourceFailure].
abstract interface class MusicSource {
  Future<MusicAccess> checkAccess();

  /// Asks the Listener when the system allows it.
  Future<MusicAccess> requestAccess();
  Future<void> openAccessSettings();

  /// The volumes that are mounted now.
  Future<List<MusicVolume>> volumes();
  Future<DiscoveredPage> tracks(String volumeId, {int afterMediaId = 0});
}
