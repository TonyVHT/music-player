import '../../../core/music/music_models.dart';
import '../../../core/text/text_normalization.dart';

enum GroupKind { album, artist, genre }

enum LibraryCategory {
  songs(null),
  albums(GroupKind.album),
  artists(GroupKind.artist),
  genres(GroupKind.genre);

  const LibraryCategory(this.group);
  final GroupKind? group;
}

enum LibrarySort { title, artist, recentlyAdded }

List<Track> sortedLibraryTracks(List<Track> tracks, LibrarySort sort) {
  final sorted = switch (sort) {
    LibrarySort.title => sortedByName(tracks, (track) => track.title),
    LibrarySort.artist => sortedByName(tracks, (track) => track.artist),
    LibrarySort.recentlyAdded => _sortedBy(
      tracks,
      (track) => track.addedOrder,
      (a, b) => b.compareTo(a),
    ),
  };
  return List.unmodifiable(sorted);
}

/// In the order of the alphabet: an accent does not send a name to the end.
List<T> sortedByName<T>(Iterable<T> items, String Function(T) nameOf) {
  final prepared = <String, String>{};
  return _sortedBy(items, (item) {
    final name = nameOf(item);
    return prepared[name] ??= searchable(name);
  }, (a, b) => a.compareTo(b));
}

/// Reads each key once. Ties keep library order, so repeated sorts are stable.
List<T> _sortedBy<T, K>(
  Iterable<T> items,
  K Function(T) keyOf,
  int Function(K, K) compare,
) {
  final keyed =
      [
        for (final (index, item) in items.indexed)
          (key: keyOf(item), index: index, item: item),
      ]..sort((a, b) {
        final result = compare(a.key, b.key);
        return result != 0 ? result : a.index.compareTo(b.index);
      });
  return [for (final entry in keyed) entry.item];
}
