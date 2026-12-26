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

List<Track> matchingLibraryTracks(
  Iterable<Track> source,
  String query,
  LibrarySort sort,
) {
  final key = searchable(query);
  final tracks = source
      .where(
        (track) =>
            key.isEmpty ||
            searchable('${track.title} ${track.artist} ${track.album}')
                .contains(key),
      )
      .toList();
  tracks.sort(switch (sort) {
    LibrarySort.recentlyAdded => (a, b) => b.addedOrder.compareTo(a.addedOrder),
    LibrarySort.title => (a, b) => a.title.toLowerCase().compareTo(
      b.title.toLowerCase(),
    ),
    LibrarySort.artist => (a, b) => a.artist.toLowerCase().compareTo(
      b.artist.toLowerCase(),
    ),
  });
  return List.unmodifiable(tracks);
}
