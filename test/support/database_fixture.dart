import 'package:drift/drift.dart';
import 'package:musixflow/core/database/app_database.dart';
import 'package:musixflow/core/music/music_models.dart';

/// Stores [tracks] and returns the row IDs they were given, as track IDs.
Future<List<String>> storeTracks(
  AppDatabase database,
  Iterable<Track> tracks,
) async => [
  for (final track in tracks)
    '${await database.into(database.tracks).insert(TracksCompanion.insert(source: Value(track.source?.toString()), title: track.title, artist: track.artist, album: track.album, albumArtist: Value(track.albumArtist), genre: track.genre, durationSeconds: track.seconds, art: Value(track.art), storageVolumeId: Value(track.storageVolumeId), imported: Value(track.imported)))}',
];

Future<void> removeTrack(AppDatabase database, String trackId) =>
    (database.delete(
      database.tracks,
    )..where((track) => track.id.equals(int.parse(trackId)))).go();
