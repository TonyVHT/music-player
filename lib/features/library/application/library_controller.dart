import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/music/music_models.dart';
import '../../../core/text/name_policy.dart';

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

class LibraryState {
  factory LibraryState({
    Iterable<Track> tracks = const [],
    Iterable<Playlist> playlists = const [],
    Iterable<String> favorites = const [],
    Iterable<AlbumId> favoriteAlbums = const [],
    Iterable<AlbumId> albumHistory = const [],
    Iterable<String> history = const [],
    String lastPlayedId = '',
  }) {
    final items = List<Track>.unmodifiable(tracks);
    return LibraryState._(
      items,
      Map.unmodifiable({for (final t in items) t.id: t}),
      groupAlbums(items),
      List.unmodifiable(playlists),
      Set.unmodifiable(favorites),
      Set.unmodifiable(favoriteAlbums),
      List.unmodifiable(history),
      List.unmodifiable(albumHistory),
      lastPlayedId,
    );
  }
  const LibraryState._(
    this.tracks,
    this.lookup,
    this.albums,
    this.playlists,
    this.favorites,
    this.favoriteAlbums,
    this.history,
    this.albumHistory,
    this.lastPlayedId,
  );
  final List<Track> tracks;
  final Map<String, Track> lookup;
  final List<Playlist> playlists;
  final Map<AlbumId, Album> albums;
  final Set<String> favorites;
  final Set<AlbumId> favoriteAlbums;
  final List<AlbumId> albumHistory;
  final List<String> history;
  final String lastPlayedId;
  Track? track(String id) => lookup[id];
  Track? get lastPlayed => track(lastPlayedId);

  LibraryState copyWith({
    Iterable<Track>? tracks,
    Iterable<Playlist>? playlists,
    Iterable<String>? favorites,
    Iterable<AlbumId>? favoriteAlbums,
    Iterable<AlbumId>? albumHistory,
    Iterable<String>? history,
    String? lastPlayedId,
  }) {
    final items = tracks == null
        ? this.tracks
        : List<Track>.unmodifiable(tracks);
    return LibraryState._(
      items,
      tracks == null
          ? lookup
          : Map.unmodifiable({for (final t in items) t.id: t}),
      tracks == null ? albums : groupAlbums(items),
      playlists == null ? this.playlists : List.unmodifiable(playlists),
      favorites == null ? this.favorites : Set.unmodifiable(favorites),
      favoriteAlbums == null
          ? this.favoriteAlbums
          : Set.unmodifiable(favoriteAlbums),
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

  void remember(String id) {
    if (state.lastPlayedId != id) state = state.copyWith(lastPlayedId: id);
  }

  void recordHistory(String id) {
    final album = state.track(id)?.albumId;
    state = state.copyWith(
      history: [id, ...state.history.where((item) => item != id)].take(50),
      albumHistory: album == null
          ? null
          : [
              album,
              ...state.albumHistory.where((item) => item != album),
            ].take(20),
    );
  }

  void toggleFavorite(String id) {
    final items = {...state.favorites};
    if (!items.add(id)) items.remove(id);
    state = state.copyWith(favorites: items);
  }

  void toggleAlbumFavorite(AlbumId id) {
    final items = {...state.favoriteAlbums};
    if (!items.add(id)) items.remove(id);
    state = state.copyWith(favoriteAlbums: items);
  }

  String createPlaylist(String name) {
    final displayName = validatedName(
      name,
      existingNames: state.playlists.map((p) => p.name),
    );
    final id = 'custom${++_sequence}';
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
    state = state.copyWith(
      playlists: state.playlists.map(
        (p) =>
            p.id == id ? Playlist.withEntries(id, displayName, p.entries) : p,
      ),
    );
  }

  void deletePlaylist(String id) => state = state.copyWith(
    playlists: state.playlists.where((p) => p.id != id),
  );
  bool addTracks(String id, Iterable<String> ids) {
    final playlist = state.playlists.firstWhere((p) => p.id == id);
    final additions = ids.toList();
    if (playlist.entries.length + additions.length > 1000) return false;
    state = state.copyWith(
      playlists: state.playlists.map(
        (p) => p.id == id
            ? Playlist.withEntries(id, p.name, [
                ...p.entries,
                for (final trackId in additions)
                  PlaybackEntry('playlist${++_sequence}', trackId),
              ])
            : p,
      ),
    );
    return true;
  }

  void removePlaylistTrack(String id, int index) {
    final p = state.playlists.firstWhere((p) => p.id == id);
    final entries = [...p.entries]..removeAt(index);
    _replaceEntries(p, entries);
  }

  void movePlaylistTrack(String id, int from, int to) {
    final p = state.playlists.firstWhere((p) => p.id == id);
    if (to < 0 ||
        to >= p.entries.length ||
        from < 0 ||
        from >= p.entries.length) {
      return;
    }
    final entries = [...p.entries];
    entries.insert(to, entries.removeAt(from));
    _replaceEntries(p, entries);
  }

  void _replaceEntries(Playlist playlist, List<PlaybackEntry> entries) =>
      state = state.copyWith(
        playlists: state.playlists.map(
          (p) => p.id == playlist.id
              ? Playlist.withEntries(p.id, p.name, entries)
              : p,
        ),
      );
}
