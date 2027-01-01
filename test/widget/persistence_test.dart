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
import 'package:musixflow/features/home/presentation/home_screen.dart';

import '../support/database_fixture.dart';
import '../support/interface_harness.dart';
import '../support/library_fixture.dart';

class _FixedStatus extends PersistenceController {
  _FixedStatus(this.status);
  final PersistenceStatus status;
  @override
  PersistenceStatus build() => status;
}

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

  testWidgets('loading hides the empty library until data is ready', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          persistenceProvider.overrideWith(
            () => _FixedStatus(PersistenceStatus.loading),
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
              persistenceProvider.overrideWith(() => _FixedStatus(status)),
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
