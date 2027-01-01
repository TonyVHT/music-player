import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/database/app_database.dart';

import '../../../support/database_fixture.dart';
import '../../../support/generated_schemas/schema.dart';
import '../../../support/library_fixture.dart';

void main() {
  test('the current schema matches its committed snapshot', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final version = database.schemaVersion;

    expect(GeneratedHelper.versions, contains(version));
    await SchemaVerifier(GeneratedHelper()).migrateAndValidate(
      database,
      version,
      options: const ValidationOptions(validateDropped: true),
    );
  });

  group('on disk', () {
    late Directory directory;
    late File file;
    setUp(() {
      directory = Directory.systemTemp.createTempSync('musixflow');
      file = File('${directory.path}/library.sqlite');
    });
    tearDown(() => directory.deleteSync(recursive: true));

    test('data survives closing and reopening', () async {
      final first = AppDatabase.open(() async => file);
      await storeTracks(first, sampleTracks);
      await first.close();

      final second = AppDatabase.open(() async => file);
      addTearDown(second.close);
      final tracks = await second.allTracks().get();
      final journal = await second
          .customSelect('PRAGMA journal_mode')
          .getSingle();

      expect(tracks.map((track) => track.title), [
        for (final track in sampleTracks) track.title,
      ]);
      expect(journal.read<String>('journal_mode'), 'wal');
    });

    test('a file from a newer version is rejected and left intact', () async {
      final newer = AppDatabase(NativeDatabase(file));
      await storeTracks(newer, sampleTracks);
      await newer.customStatement('PRAGMA user_version = 99');
      await newer.close();

      final current = AppDatabase(NativeDatabase(file));
      await expectLater(
        current.allTracks().get(),
        throwsA(
          isA<UnsupportedSchemaVersion>().having(
            (error) => '$error',
            'message',
            contains('99'),
          ),
        ),
      );
      await current.close();

      final raw = NativeDatabase(file);
      addTearDown(raw.close);
      await raw.ensureOpen(_NoMigration(99));
      final rows = await raw.runSelect('SELECT count(*) AS n FROM tracks', []);
      expect(rows.single['n'], sampleTracks.length);
    });
  });

  test('a removed track ID is never assigned again', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final [removed] = await storeTracks(database, sampleTracks.take(1));
    await removeTrack(database, removed);

    final [added] = await storeTracks(database, sampleTracks.take(1));

    expect(added, isNot(removed));
  });
}

class _NoMigration implements QueryExecutorUser {
  _NoMigration(this.schemaVersion);
  @override
  final int schemaVersion;
  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}
