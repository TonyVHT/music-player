import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/music/music_models.dart';
import '../../../core/text/name_policy.dart';
import '../domain/library_repository.dart';
import 'library_index.dart';

export '../../../core/text/text_normalization.dart' show searchable;

final libraryProvider = NotifierProvider<LibraryController, LibraryState>(
  LibraryController.new,
);
final libraryTracksProvider = Provider<List<Track>>((ref) => const []);
final visibleLibraryProvider = Provider<LibraryState>(
  (ref) => ref.watch(libraryProvider),
);
final visibleTracksProvider = Provider<List<Track>>(
  (ref) => ref.watch(visibleLibraryProvider.select((value) => value.tracks)),
);

/// Occurrences allowed in one custom playlist (BR-04).
const maxPlaylistTracks = 10000;

/// Listening history kept, without duplicates (BR-06).
const maxRecentTracks = 50;
const maxRecentAlbums = 20;

class LibraryState {
  factory LibraryState({
    Iterable<Track> tracks = const [],
    Iterable<Playlist> playlists = const [],
    Iterable<String> favorites = const [],
    Iterable<AlbumId> favoriteAlbums = const [],
    Map<AlbumId, Cover> albumCovers = const {},
    Iterable<AlbumId> albumHistory = const [],
    Iterable<String> history = const [],
    String lastPlayedId = '',
  }) => LibraryState._(
    LibraryIndex(tracks),
    List.unmodifiable(playlists),
    Set.unmodifiable(favorites),
    Set.unmodifiable(favoriteAlbums),
    Map.unmodifiable(albumCovers),
    List.unmodifiable(history),
    List.unmodifiable(albumHistory),
    lastPlayedId,
  );
  const LibraryState._(
    this.index,
    this.playlists,
    this.favorites,
    this.favoriteAlbums,
    this.albumCovers,
    this.history,
    this.albumHistory,
    this.lastPlayedId,
  );
  final LibraryIndex index;
  final List<Playlist> playlists;
  final Set<String> favorites;
  final Set<AlbumId> favoriteAlbums;

  /// Only the covers chosen by the Listener.
  final Map<AlbumId, Cover> albumCovers;
  final List<AlbumId> albumHistory;
  final List<String> history;
  final String lastPlayedId;
  List<Track> get tracks => index.tracks;
  Map<String, Track> get lookup => index.lookup;
  Map<AlbumId, Album> get albums => index.albums;
  LibraryCollections get collections => LibraryCollections(
    playlists: playlists,
    favorites: favorites,
    favoriteAlbums: favoriteAlbums,
    albumCovers: albumCovers,
    history: history,
    albumHistory: albumHistory,
  );
  Track? track(String id) => lookup[id];
  Track? get lastPlayed => track(lastPlayedId);

  LibraryState copyWith({
    Iterable<Track>? tracks,
    Iterable<Playlist>? playlists,
    Iterable<String>? favorites,
    Iterable<AlbumId>? favoriteAlbums,
    Map<AlbumId, Cover>? albumCovers,
    Iterable<AlbumId>? albumHistory,
    Iterable<String>? history,
    String? lastPlayedId,
  }) {
    return LibraryState._(
      tracks == null ? index : LibraryIndex(tracks),
      playlists == null ? this.playlists : List.unmodifiable(playlists),
      favorites == null ? this.favorites : Set.unmodifiable(favorites),
      favoriteAlbums == null
          ? this.favoriteAlbums
          : Set.unmodifiable(favoriteAlbums),
      albumCovers == null ? this.albumCovers : Map.unmodifiable(albumCovers),
      history == null ? this.history : List.unmodifiable(history),
      albumHistory == null
          ? this.albumHistory
          : List.unmodifiable(albumHistory),
      lastPlayedId ?? this.lastPlayedId,
    );
  }
}

class LibraryController extends Notifier<LibraryState> {
  int _sequence = 0;
  @override
  LibraryState build() =>
      LibraryState(tracks: ref.watch(libraryTracksProvider));

  /// Replaces the initial state with the one saved in an earlier run.
  void restore(
    List<Track> tracks,
    LibraryCollections collections, {
    required String lastPlayedId,
  }) => state = LibraryState(
    tracks: tracks,
    playlists: collections.playlists,
    favorites: collections.favorites,
    favoriteAlbums: collections.favoriteAlbums,
    albumCovers: collections.albumCovers,
    history: collections.history,
    albumHistory: collections.albumHistory,
    lastPlayedId: lastPlayedId,
  );

  /// Replaces the library after a completed scan, dropping every reference to
  /// tracks and albums that are gone (BR-13). Unchanged collections keep their
  /// instance, so they are not stored again.
  void replaceTracks(List<Track> tracks) {
    final index = LibraryIndex(tracks);
    bool isKnown(String trackId) => index.lookup.containsKey(trackId);
    bool hasTracks(AlbumId album) => index.albums.containsKey(album);
    state = LibraryState._(
      index,
      state.playlists.every((playlist) => playlist.trackIds.every(isKnown))
          ? state.playlists
          : List.unmodifiable([
              for (final playlist in state.playlists)
                if (playlist.trackIds.every(isKnown))
                  playlist
                else
                  playlist.copyWith(
                    entries: playlist.entries.where(
                      (entry) => isKnown(entry.trackId),
                    ),
                  ),
            ]),
      state.favorites.every(isKnown)
          ? state.favorites
          : Set.unmodifiable(state.favorites.where(isKnown)),
      state.favoriteAlbums.every(hasTracks)
          ? state.favoriteAlbums
          : Set.unmodifiable(state.favoriteAlbums.where(hasTracks)),
      state.albumCovers.keys.every(hasTracks)
          ? state.albumCovers
          : Map.unmodifiable({
              for (final MapEntry(key: album, value: cover)
                  in state.albumCovers.entries)
                if (hasTracks(album)) album: cover,
            }),
      state.history.every(isKnown)
          ? state.history
          : List.unmodifiable(state.history.where(isKnown)),
      state.albumHistory.every(hasTracks)
          ? state.albumHistory
          : List.unmodifiable(state.albumHistory.where(hasTracks)),
      isKnown(state.lastPlayedId) ? state.lastPlayedId : '',
    );
  }

  void remember(String id) {
    if (state.lastPlayedId != id) state = state.copyWith(lastPlayedId: id);
  }

  void recordHistory(String id) {
    final album = state.track(id)?.albumId;
    state = state.copyWith(
      history: [
        id,
        ...state.history.where((item) => item != id),
      ].take(maxRecentTracks),
      albumHistory: album == null
          ? null
          : [
              album,
              ...state.albumHistory.where((item) => item != album),
            ].take(maxRecentAlbums),
    );
  }

  void toggleFavorite(String id) {
    final favorites = {...state.favorites};
    if (!favorites.add(id)) favorites.remove(id);
    state = state.copyWith(favorites: favorites);
  }

  /// Does nothing for an album that a scan removed while its screen was open.
  void toggleAlbumFavorite(AlbumId id) {
    if (!state.albums.containsKey(id)) return;
    final favorites = {...state.favoriteAlbums};
    if (!favorites.add(id)) favorites.remove(id);
    state = state.copyWith(favoriteAlbums: favorites);
  }

  /// Null goes back to the cover of the album's own files. Does nothing for an
  /// album that a scan removed while the cover was being chosen.
  void setAlbumCover(AlbumId id, Cover? cover) {
    if (!state.albums.containsKey(id)) return;
    state = state.copyWith(
      albumCovers: cover == null
          ? ({...state.albumCovers}..remove(id))
          : {...state.albumCovers, id: cover},
    );
  }

  /// Null goes back to the cover of the playlist's first track.
  void setPlaylistCover(String id, Cover? cover) =>
      _replacePlaylist(_playlist(id).copyWith(cover: () => cover));

  void togglePlaylistFavorite(String id) {
    final playlist = _playlist(id);
    _replacePlaylist(playlist.copyWith(isFavorite: !playlist.isFavorite));
  }

  String createPlaylist(String name) {
    final displayName = validatedName(
      name,
      existingNames: state.playlists.map((p) => p.name),
    );
    String id;
    do {
      id = 'custom${++_sequence}';
    } while (state.playlists.any((playlist) => playlist.id == id));
    state = state.copyWith(
      playlists: [...state.playlists, Playlist(id, displayName, [])],
    );
    return id;
  }

  void renamePlaylist(String id, String name) {
    final displayName = validatedName(
      name,
      existingNames: state.playlists
          .where((p) => p.id != id)
          .map((p) => p.name),
    );
    _replacePlaylist(_playlist(id).copyWith(name: displayName));
  }

  void deletePlaylist(String id) => state = state.copyWith(
    playlists: state.playlists.where((p) => p.id != id),
  );

  /// Returns false, adding nothing, when the playlist would exceed its limit.
  bool addTracks(String id, Iterable<String> ids) {
    final playlist = _playlist(id);
    final additions = ids.toList();
    if (playlist.entries.length + additions.length > maxPlaylistTracks) {
      return false;
    }
    _replaceEntries(playlist, [
      ...playlist.entries,
      for (final trackId in additions)
        PlaybackEntry('playlist${++_sequence}', trackId),
    ]);
    return true;
  }

  void removePlaylistTrack(String id, int index) {
    final playlist = _playlist(id);
    _replaceEntries(playlist, [...playlist.entries]..removeAt(index));
  }

  void movePlaylistTrack(String id, int from, int to) {
    final playlist = _playlist(id);
    final length = playlist.entries.length;
    if (to < 0 || to >= length || from < 0 || from >= length) return;
    final entries = [...playlist.entries];
    entries.insert(to, entries.removeAt(from));
    _replaceEntries(playlist, entries);
  }

  Playlist _playlist(String id) =>
      state.playlists.firstWhere((playlist) => playlist.id == id);

  void _replaceEntries(Playlist playlist, List<PlaybackEntry> entries) =>
      _replacePlaylist(playlist.copyWith(entries: entries));

  void _replacePlaylist(Playlist playlist) => state = state.copyWith(
    playlists: state.playlists.map((p) => p.id == playlist.id ? playlist : p),
  );
}
