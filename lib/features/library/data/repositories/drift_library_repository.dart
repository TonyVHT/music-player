import 'package:drift/drift.dart';

import '../../../../app/error_reporting.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/track_ids.dart';
import '../../../../core/music/music_models.dart';
import '../../../../core/text/text_normalization.dart';
import '../../domain/library_repository.dart';

class DriftLibraryRepository implements LibraryRepository {
  const DriftLibraryRepository(this._database);
  final AppDatabase _database;

  @override
  Future<List<Track>> loadTracks() async => [
    for (final row in await _database.allTracks().get())
      Track(
        '${row.id}',
        row.title,
        row.artist,
        row.album,
        row.genre,
        row.durationSeconds,
        row.art,
        source: row.source == null ? null : Uri.parse(row.source!),
        albumArtist: row.albumArtist,
        storageVolumeId: row.storageVolumeId,
        trackNumber: row.trackNumber,
        imported: row.imported,
        addedOrder: row.id,
      ),
  ];

  @override
  Future<LibraryCollections> loadCollections() async {
    try {
      // Nothing can be waiting to use an image before the app has loaded.
      await _database.deleteUnusedCoverImages();
    } catch (error, stack) {
      // Without free space the library can still be read.
      reportError(error, stack, 'while deleting unused covers');
    }
    return _database.transaction(_readCollections);
  }

  Future<LibraryCollections> _readCollections() async {
    final trackIds = <String, List<String>>{};
    for (final row in await _database.allPlaylistTracks().get()) {
      (trackIds[row.playlistId] ??= []).add('${row.trackId}');
    }
    final favoriteAlbums = await _database
        .select(_database.favoriteAlbums)
        .get();
    final recentAlbums = await (_database.select(
      _database.recentAlbums,
    )..orderBy([(row) => OrderingTerm.asc(row.position)])).get();
    return LibraryCollections(
      playlists: [
        for (final row in await _database.allPlaylists().get())
          Playlist(
            row.id,
            row.name,
            trackIds[row.id] ?? const [],
            cover: _cover(row.coverImageId, row.coverDesign, row.coverColor),
            isFavorite: row.isFavorite,
          ),
      ],
      favorites: {
        for (final row in await _database.favoriteTrackIds().get())
          '${row.trackId}',
      },
      favoriteAlbums: {
        for (final row in favoriteAlbums) _albumId(row.albumKey, row.artistKey),
      },
      albumCovers: {
        for (final row in await _database.select(_database.albumCovers).get())
          _albumId(row.albumKey, row.artistKey): ?_cover(
            row.coverImageId,
            row.coverDesign,
            row.coverColor,
          ),
      },
      history: [for (final id in await _database.recentTrackIds().get()) '$id'],
      albumHistory: [
        for (final row in recentAlbums) _albumId(row.albumKey, row.artistKey),
      ],
    );
  }

  @override
  Future<void> saveCollections(
    LibraryCollections next, {
    required LibraryCollections previous,
  }) => _database.transaction(() async {
    if (!identical(next.playlists, previous.playlists)) {
      await _savePlaylists(next.playlists, previous.playlists);
    }
    if (!identical(next.favorites, previous.favorites)) {
      await _database.removeFavoriteTracks(
        encodeTrackIds(previous.favorites.difference(next.favorites)),
      );
      await _database.addFavoriteTracks(
        encodeTrackIds(next.favorites.difference(previous.favorites)),
      );
    }
    if (!identical(next.favoriteAlbums, previous.favoriteAlbums)) {
      await _database.delete(_database.favoriteAlbums).go();
      await _database.batch(
        (batch) => batch.insertAll(_database.favoriteAlbums, [
          for (final album in next.favoriteAlbums)
            FavoriteAlbumRow(
              albumKey: album.name ?? '',
              artistKey: album.artist ?? '',
            ),
        ]),
      );
    }
    if (!identical(next.albumCovers, previous.albumCovers)) {
      await _database.delete(_database.albumCovers).go();
      await _database.batch(
        (batch) => batch.insertAll(_database.albumCovers, [
          for (final MapEntry(key: album, value: cover)
              in next.albumCovers.entries)
            AlbumCoverRow(
              albumKey: album.name ?? '',
              artistKey: album.artist ?? '',
              coverImageId: _imageId(cover),
              coverDesign: _design(cover)?.design.name,
              coverColor: _design(cover)?.color.name,
            ),
        ]),
      );
    }
    if (!identical(next.history, previous.history)) {
      await _database.delete(_database.recentTracks).go();
      await _database.insertRecentTracks(encodeTrackIds(next.history));
    }
    if (!identical(next.albumHistory, previous.albumHistory)) {
      await _database.delete(_database.recentAlbums).go();
      await _database.batch(
        (batch) => batch.insertAll(_database.recentAlbums, [
          for (final (position, album) in next.albumHistory.indexed)
            RecentAlbumRow(
              position: position,
              albumKey: album.name ?? '',
              artistKey: album.artist ?? '',
            ),
        ]),
      );
    }
  });

  Future<void> _savePlaylists(List<Playlist> next, List<Playlist> saved) async {
    final previous = {for (final playlist in saved) playlist.id: playlist};
    final retained = {for (final playlist in next) playlist.id};
    for (final id in previous.keys) {
      if (!retained.contains(id)) await _database.deletePlaylist(id);
    }
    for (final playlist in next) {
      final before = previous[playlist.id];
      if (before != null && before.name != playlist.name) {
        await _database.releasePlaylistName(playlist.id);
      }
    }
    for (final (position, playlist) in next.indexed) {
      final before = previous[playlist.id];
      if (identical(before, playlist) &&
          position < saved.length &&
          identical(saved[position], playlist)) {
        continue;
      }
      await _database.upsertPlaylist(
        playlist.id,
        position,
        playlist.name,
        identityKey(playlist.name),
        _imageId(playlist.cover),
        _design(playlist.cover)?.design.name,
        _design(playlist.cover)?.color.name,
        playlist.isFavorite,
      );
      if (before != null && _sameTracks(before.trackIds, playlist.trackIds)) {
        continue;
      }
      await _database.clearPlaylistTracks(playlist.id);
      await _database.insertPlaylistTracks(
        playlist.id,
        encodeTrackIds(playlist.trackIds),
      );
    }
  }

  static bool _sameTracks(List<String> first, List<String> second) =>
      first.length == second.length &&
      first.indexed.every((item) => item.$2 == second[item.$1]);

  static int? _imageId(Cover? cover) =>
      cover is ImageCover ? cover.imageId : null;
  static DesignedCover? _design(Cover? cover) =>
      cover is DesignedCover ? cover : null;

  static Cover? _cover(int? imageId, String? design, String? color) => switch ((
    CoverDesign.values.asNameMap()[design],
    CoverColor.values.asNameMap()[color],
  )) {
    _ when imageId != null => ImageCover(imageId),
    (final design?, final color?) => DesignedCover(design, color),
    _ => null,
  };

  static AlbumId _albumId(String albumKey, String artistKey) => (
    name: albumKey.isEmpty ? null : albumKey,
    artist: artistKey.isEmpty ? null : artistKey,
  );
}
