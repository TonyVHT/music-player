import '../../../core/music/music_models.dart';
import 'library_query.dart';

/// Lookups derived from one immutable track list. State copies share the
/// index, and each lookup walks the library once, when first needed.
class LibraryIndex {
  LibraryIndex(Iterable<Track> tracks) : tracks = List.unmodifiable(tracks);

  final List<Track> tracks;
  late final Map<String, Track> lookup = Map.unmodifiable({
    for (final track in tracks) track.id: track,
  });
  late final Map<AlbumId, Album> albums = groupAlbums(tracks);
  late final Map<String, List<Track>> artists = _group((t) => t.artist);
  late final Map<String, List<Track>> genres = _group((t) => t.genre);
  late final Map<String, int> _positions = {
    for (final (index, track) in tracks.indexed) track.id: index,
  };
  final _sorted = <LibrarySort, List<Track>>{};

  List<Track> sortedBy(LibrarySort sort) =>
      _sorted[sort] ??= sortedLibraryTracks(tracks, sort);

  /// The known tracks among [ids], in library order.
  List<Track> inLibraryOrder(Iterable<String> ids) {
    if (ids.isEmpty) return const [];
    final positions = [
      for (final id in ids)
        if (_positions[id] case final int position) position,
    ]..sort();
    return [for (final position in positions) tracks[position]];
  }

  Map<String, List<Track>> _group(String Function(Track) nameOf) {
    final groups = <String, List<Track>>{};
    for (final track in tracks) {
      (groups[nameOf(track)] ??= []).add(track);
    }
    return Map.unmodifiable({
      for (final group in groups.entries)
        group.key: List<Track>.unmodifiable(group.value),
    });
  }
}
