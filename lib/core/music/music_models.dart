import '../text/text_normalization.dart';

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
    this.imported = false,
    this.addedOrder = 0,
  });

  final String id, title, artist, album, genre;
  final int seconds, art, addedOrder;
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
  Track withAddedOrder(int value) => Track(
    id,
    title,
    artist,
    album,
    genre,
    seconds,
    art,
    source: source,
    albumArtist: albumArtist,
    storageVolumeId: storageVolumeId,
    imported: imported,
    addedOrder: value,
  );
  final bool imported;
}

class Album {
  Album(Iterable<Track> tracks) : tracks = List.unmodifiable(tracks);
  final List<Track> tracks;
  AlbumId get id => tracks.first.albumId;
  String get name => tracks.first.album;
  String get artist => tracks.first.effectiveAlbumArtist;
  int get art => tracks.first.art;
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
  factory Playlist(String id, String name, Iterable<String> tracks) =>
      Playlist.withEntries(id, name, [
        for (final (index, trackId) in tracks.indexed)
          PlaybackEntry('$id-seed-$index', trackId),
      ]);

  factory Playlist.withEntries(
    String id,
    String name,
    Iterable<PlaybackEntry> entries,
  ) {
    final items = List<PlaybackEntry>.unmodifiable(entries);
    return Playlist._(
      id,
      name,
      items,
      List<String>.unmodifiable(items.map((entry) => entry.trackId)),
    );
  }
  const Playlist._(this.id, this.name, this.entries, this.trackIds);

  final String id, name;
  final List<PlaybackEntry> entries;
  final List<String> trackIds;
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
