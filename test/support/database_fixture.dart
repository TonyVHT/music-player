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

/// Makes each change of data fail, as without free space, until
/// [acceptWrites].
Future<void> refuseWrites(AppDatabase database) => _eachWrite(
  database,
  (name, table, change) =>
      'CREATE TEMP TRIGGER $name BEFORE $change ON main.$table '
      "BEGIN SELECT RAISE(ABORT, 'no space'); END",
);

Future<void> acceptWrites(AppDatabase database) =>
    _eachWrite(database, (name, _, _) => 'DROP TRIGGER $name');

Future<void> _eachWrite(
  AppDatabase database,
  String Function(String name, String table, String change) statement,
) async {
  for (final table in database.allTables) {
    for (final change in const ['INSERT', 'UPDATE', 'DELETE']) {
      final name = 'refuse_${change}_${table.actualTableName}';
      await database.customStatement(
        statement(name, table.actualTableName, change),
      );
    }
  }
}
