import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musixflow/app/app.dart';
import 'package:musixflow/app/audio_engine_provider.dart';
import 'package:musixflow/app/bootstrap.dart';
import 'package:musixflow/app/persistence.dart';
import 'package:musixflow/app/preferences.dart';
import 'package:musixflow/core/database/app_database.dart';
import 'package:musixflow/features/collections/presentation/playlist_detail_screen.dart';
import 'package:musixflow/features/home/presentation/home_screen.dart';

import '../support/database_fixture.dart';
import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

void main() {
  testWidgets('a playlist made in one run is there in the next', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() => storeTracks(database, sampleTracks));
    final repositories = driftRepositories(database);

    Future<void> launch() async {
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            repositoriesProvider.overrideWithValue(repositories),
            savedPreferencesProvider.overrideWithValue(
              const Preferences(language: 'es'),
            ),
            audioEngineFactoryProvider.overrideWithValue(
              InterfaceAudioEngine.new,
            ),
          ],
          child: const App(),
        ),
      );
      for (
        var i = 0;
        i < 100 && find.byType(HomeScreen).evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(pumpEventQueue);
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    await launch();
    expect(find.text('A contraluz'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('nav-1')));
    await tapVisible(tester, find.byKey(const ValueKey('create-playlist')));
    await tester.enterText(find.byKey(const ValueKey('name-input')), 'Viaje');
    await tapVisible(tester, find.byKey(const ValueKey('save-name')));
    await tester.runAsync(pumpEventQueue);

    await launch();
    await tapVisible(tester, find.byKey(const ValueKey('nav-1')));
    expect(find.text('Viaje'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(database.close);
  });

  testWidgets('a playlist that cannot be saved says so on its own page', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoriesProvider.overrideWithValue(driftRepositories(database)),
        ],
        child: const App(),
      ),
    );
    await tester.runAsync(pumpEventQueue);
    await tester.pumpAndSettle();
    await tester.runAsync(() => refuseWrites(database));
    await tapVisible(tester, find.byKey(const ValueKey('nav-1')));
    await tapVisible(tester, find.byKey(const ValueKey('create-playlist')));
    await tester.enterText(find.byKey(const ValueKey('name-input')), 'Viaje');
    await tapVisible(tester, find.byKey(const ValueKey('save-name')));
    await tester.runAsync(pumpEventQueue);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNotNull);

    expect(find.byType(PlaylistDetailScreen), findsOneWidget);
    final message = find.textContaining('could not be saved');
    expect(message.hitTestable(), findsOneWidget);

    await tester.runAsync(() => acceptWrites(database));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle(const Duration(seconds: 4));
    await tapVisible(tester, find.text('Try again'));
    await tester.runAsync(pumpEventQueue);
    await tester.pumpAndSettle();
    expect(message, findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(database.close);
  });

  testWidgets('a change is not called complete while nothing is stored', (
    tester,
  ) async {
    final status = FixedPersistence(PersistenceStatus.saveFailed);
    await mountInterface(
      tester,
      overrides: [persistenceProvider.overrideWith(() => status)],
    );
    final complete = find.descendant(
      of: find.byType(SnackBar),
      matching: find.textContaining('Listo.'),
    );
    final failed = find.descendant(
      of: find.byType(SnackBar),
      matching: find.textContaining('No se pudieron guardar'),
    );
    Future<void> addToQueue() async {
      await tapVisible(tester, find.byTooltip('Más acciones').first);
      await tapVisible(tester, find.text('Añadir a la cola'));
    }

    await addToQueue();
    expect(failed, findsOneWidget);
    expect(complete, findsNothing);

    status.status = PersistenceStatus.ready;
    await tester.pumpAndSettle();
    expect(failed, findsNothing);
    await addToQueue();
    expect(complete, findsOneWidget);
  });

  testWidgets('loading hides the empty library until data is ready', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          persistenceProvider.overrideWith(
            () => FixedPersistence(PersistenceStatus.loading),
          ),
        ],
        child: const App(),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(HomeScreen), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  for (final (size, scale) in [
    (const Size(360, 760), 1.0),
    (const Size(320, 568), 2.0),
    (const Size(568, 320), 2.0),
  ]) {
    for (final (status, message) in [
      (PersistenceStatus.loadFailed, 'No se pudo abrir'),
      (PersistenceStatus.saveFailed, 'No se pudieron guardar'),
    ]) {
      testWidgets('$status stays visible at $size, $scale', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              persistenceProvider.overrideWith(() => FixedPersistence(status)),
              savedPreferencesProvider.overrideWithValue(
                const Preferences(language: 'es'),
              ),
            ],
            child: MediaQuery.fromView(
              view: tester.view,
              child: Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: const App(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining(message), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
