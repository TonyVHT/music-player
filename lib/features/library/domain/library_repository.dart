import '../../../core/music/music_models.dart';

/// The Listener's data about the library, apart from its tracks.
class LibraryCollections {
  const LibraryCollections({
    this.playlists = const [],
    this.favorites = const {},
    this.favoriteAlbums = const {},
    this.albumCovers = const {},
    this.history = const [],
    this.albumHistory = const [],
  });
  final List<Playlist> playlists;
  final Set<String> favorites;
  final Set<AlbumId> favoriteAlbums;
  final Map<AlbumId, Cover> albumCovers;
  final List<String> history;
  final List<AlbumId> albumHistory;

  /// Collections are immutable, so equal instances mean nothing changed.
  @override
  bool operator ==(Object other) =>
      other is LibraryCollections &&
      identical(playlists, other.playlists) &&
      identical(favorites, other.favorites) &&
      identical(favoriteAlbums, other.favoriteAlbums) &&
      identical(albumCovers, other.albumCovers) &&
      identical(history, other.history) &&
      identical(albumHistory, other.albumHistory);

  @override
  int get hashCode => Object.hash(
    identityHashCode(playlists),
    identityHashCode(favorites),
    identityHashCode(favoriteAlbums),
    identityHashCode(albumCovers),
    identityHashCode(history),
    identityHashCode(albumHistory),
  );
}

abstract interface class LibraryRepository {
  Future<List<Track>> loadTracks();
  Future<LibraryCollections> loadCollections();

  /// Atomically stores what changed in [next] since [previous], the value last
  /// loaded or saved. Unchanged collections must keep the same instance.
  Future<void> saveCollections(
    LibraryCollections next, {
    required LibraryCollections previous,
  });
}
