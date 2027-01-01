import '../../../core/music/music_models.dart';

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

/// Ties keep library order, so repeated sorts are stable.
List<Track> sortedLibraryTracks(List<Track> tracks, LibrarySort sort) {
  final names = switch (sort) {
    LibrarySort.recentlyAdded => null,
    LibrarySort.title => [for (final t in tracks) t.title.toLowerCase()],
    LibrarySort.artist => [for (final t in tracks) t.artist.toLowerCase()],
  };
  final order = List.generate(tracks.length, (index) => index)
    ..sort((a, b) {
      final result = names == null
          ? tracks[b].addedOrder.compareTo(tracks[a].addedOrder)
          : names[a].compareTo(names[b]);
      return result != 0 ? result : a.compareTo(b);
    });
  return List.unmodifiable([for (final index in order) tracks[index]]);
}
