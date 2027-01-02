import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;

part 'app_database.g.dart';

@DriftDatabase(include: {'tables.drift', 'queries.drift'})
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the located file on a background isolate, creating it when absent.
  /// The first query reports any failure to locate or open it.
  AppDatabase.open(Future<File> Function() locate)
    : super(
        LazyDatabase(
          () async => NativeDatabase.createInBackground(
            await locate(),
            setup: _configure,
          ),
        ),
      );

  // WAL commits survive the process being killed, and NORMAL avoids syncing
  // the disk for every playback checkpoint.
  static void _configure(CommonDatabase database) => database
    ..execute('PRAGMA journal_mode = WAL')
    ..execute('PRAGMA synchronous = NORMAL');

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from > to) throw UnsupportedSchemaVersion(from, to);
      if (from < 2) {
        // Chosen covers.
        await migrator.createTable(coverImages);
        await migrator.createTable(albumCovers);
        await migrator.addColumn(playlists, playlists.coverImageId);
        await migrator.addColumn(playlists, playlists.coverDesign);
        await migrator.addColumn(playlists, playlists.coverColor);
      }
      if (from < 3) {
        // The parametric equalizer.
        await migrator.addColumn(equalizer, equalizer.tuning);
        await migrator.addColumn(equalizerPresets, equalizerPresets.tuning);
      }
      if (from < 4) {
        // The format of each file, filled by the next scan.
        await migrator.addColumn(tracks, tracks.revision);
        await migrator.addColumn(tracks, tracks.codec);
        await migrator.addColumn(tracks, tracks.container);
        await migrator.addColumn(scannedTracks, scannedTracks.revision);
        await migrator.addColumn(scannedTracks, scannedTracks.codec);
        await migrator.addColumn(scannedTracks, scannedTracks.container);
      }
      // Version 5 added favorite playlists.
      await migrator.addColumn(playlists, playlists.isFavorite);
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

/// The file belongs to a version this build cannot migrate; it is left as is.
class UnsupportedSchemaVersion implements Exception {
  const UnsupportedSchemaVersion(this.stored, this.supported);
  final int stored, supported;

  @override
  String toString() =>
      'Database schema $stored cannot be opened as version $supported';
}
