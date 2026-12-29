import '../text/text_normalization.dart';
import 'cover.dart';

export 'cover.dart';

typedef AlbumId = ({String? name, String? artist});

// Unicode normalization is costly and tracks are immutable, so each track's
// derived keys are computed once and released with it.
final _albumIds = Expando<AlbumId>();
final _searchKeys = Expando<String>();

class Track {
  const Track(
    this.id,
    this.title,
    this.artist,
    this.album,
    this.genre,
    this.seconds,
    this.art, {
    this.source,
    this.albumArtist,
    this.storageVolumeId,
    this.trackNumber,
    this.imported = false,
    this.addedOrder = 0,
  });

  /// Missing tags are empty strings; the interface shows a localized label.
  final String id, title, artist, album, genre;
  final int seconds, art, addedOrder;

  /// Position in the album. Later discs have higher numbers than earlier ones.
  final int? trackNumber;
  final Uri? source;
  final String? albumArtist;
  final String? storageVolumeId;
  String get effectiveAlbumArtist =>
      albumArtist?.trim().isNotEmpty == true ? albumArtist! : artist;
  AlbumId get albumId => _albumIds[this] ??= (
    name: album.trim().isEmpty ? null : identityKey(album),
    artist: effectiveAlbumArtist.trim().isEmpty
        ? null
        : identityKey(effectiveAlbumArtist),
  );
  String get searchKey =>
      _searchKeys[this] ??= searchable('$title $artist $album');
  final bool imported;
}

class Album {
  /// Orders tracks by number; those without one keep their order at the end.
  Album(Iterable<Track> tracks) : tracks = _inAlbumOrder(tracks);
  final List<Track> tracks;
  AlbumId get id => tracks.first.albumId;
  String get name => tracks.first.album;
  String get artist => tracks.first.effectiveAlbumArtist;

  static List<Track> _inAlbumOrder(Iterable<Track> tracks) {
    if (tracks.every((track) => track.trackNumber == null)) {
      return List.unmodifiable(tracks);
    }
    final positioned = tracks.indexed.toList()
      ..sort((first, second) {
        final (firstNumber, secondNumber) = (
          first.$2.trackNumber,
          second.$2.trackNumber,
        );
        if (firstNumber == secondNumber) return first.$1.compareTo(second.$1);
        if (firstNumber == null) return 1;
        if (secondNumber == null) return -1;
        return firstNumber.compareTo(secondNumber);
      });
    return List.unmodifiable(positioned.map((item) => item.$2));
  }
}

Map<AlbumId, Album> groupAlbums(Iterable<Track> tracks) {
  final groups = <AlbumId, List<Track>>{};
  for (final track in tracks) {
    (groups[track.albumId] ??= []).add(track);
  }
  return Map.unmodifiable({
    for (final group in groups.entries) group.key: Album(group.value),
  });
}

class PlaybackEntry {
  const PlaybackEntry(this.id, this.trackId);
  final String id, trackId;
}

class Playlist {
  factory Playlist(
    String id,
    String name,
    Iterable<String> tracks, {
    Cover? cover,
  }) => Playlist.withEntries(id, name, cover: cover, [
    for (final (index, trackId) in tracks.indexed)
      PlaybackEntry('$id-seed-$index', trackId),
  ]);

  factory Playlist.withEntries(
    String id,
    String name,
    Iterable<PlaybackEntry> entries, {
    Cover? cover,
  }) {
    final items = List<PlaybackEntry>.unmodifiable(entries);
    return Playlist._(
      id,
      name,
      items,
      List<String>.unmodifiable(items.map((entry) => entry.trackId)),
      cover,
    );
  }
  const Playlist._(this.id, this.name, this.entries, this.trackIds, this.cover);

  final String id, name;
  final List<PlaybackEntry> entries;
  final List<String> trackIds;

  /// Null shows the cover of the first track.
  final Cover? cover;

  Playlist copyWith({
    String? name,
    Iterable<PlaybackEntry>? entries,
    Cover? Function()? cover,
  }) => Playlist.withEntries(
    id,
    name ?? this.name,
    entries ?? this.entries,
    cover: cover == null ? this.cover : cover(),
  );
}

class EqualizerPreset {
  EqualizerPreset(
    this.id,
    this.name,
    Iterable<double> gains, {
    this.automatic = true,
    this.preamp = 0,
  }) : gains = List.unmodifiable(gains);

  final String id, name;
  final List<double> gains;
  final bool automatic;
  final double preamp;
}

enum PlaybackRepeatMode { off, queue, one }
