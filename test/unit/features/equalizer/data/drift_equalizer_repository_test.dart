import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/database/app_database.dart';
import 'package:musixflow/features/equalizer/data/repositories/drift_equalizer_repository.dart';
import 'package:musixflow/features/equalizer/domain/equalizer_state.dart';

import '../../../../support/equalizer_fixture.dart';

void main() {
  late AppDatabase database;
  late DriftEqualizerRepository repository;
  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftEqualizerRepository(database);
  });
  tearDown(() => database.close());

  test('the first launch has no saved state', () async {
    expect(await repository.load(), isNull);
  });

  test('the adjustment and presets survive, then get replaced', () async {
    final gains = [for (var i = 0; i < 10; i++) i / 2 - 2];
    final bands = standardBandsWith(gains);
    final state = EqualizerState(
      eqEnabled: true,
      bands: bands,
      automaticPreamp: false,
      manualPreamp: -3.5,
      preset: 'preset2',
      presets: [
        EqualizerPreset('preset2', 'Mío', bands, automatic: false, preamp: -6),
        EqualizerPreset('preset1', 'Zen', [
          const EqualizerBand(105.5, gain: 2.3, q: .71, isShelf: true),
          ...standardBands.skip(1),
        ]),
      ],
    );
    await repository.save(state);

    final loaded = (await repository.load())!;
    expect(loaded.eqEnabled, isTrue);
    expect(loaded.bands.gains, gains);
    expect(loaded.automaticPreamp, isFalse);
    expect(loaded.manualPreamp, -3.5);
    expect(loaded.preset, 'preset2');
    expect(loaded.presets.map((p) => p.name), ['Mío', 'Zen']);
    expect(loaded.presets.first.bands.gains, gains);
    expect(
      loaded.presets.last.bands.first,
      const EqualizerBand(105.5, gain: 2.3, q: .71, isShelf: true),
    );
    expect(loaded.presets.last.bands.skip(1), standardBands.skip(1));
    expect(loaded.presets.first.automatic, isFalse);
    expect(loaded.presets.first.preamp, -6);

    await repository.save(state.copyWith(preset: '', presets: const []));
    expect((await repository.load())!.presets, isEmpty);
  });

  test('moving a band does not write the presets again', () async {
    final state = EqualizerState(
      presets: [EqualizerPreset('preset1', 'Zen', standardBands)],
    );
    await repository.save(state);
    var writes = 0;
    final subscription = database
        .tableUpdates(TableUpdateQuery.onTable(database.equalizerPresets))
        .listen((_) => writes++);
    addTearDown(subscription.cancel);

    final moved = state.copyWith(manualPreamp: -2);
    await repository.save(moved, previous: state);
    await pumpEventQueue();
    expect(writes, 0);
    final loaded = (await repository.load())!;
    expect(loaded.manualPreamp, -2);
    expect(loaded.presets.single.name, 'Zen');

    await repository.save(moved.copyWith(presets: const []), previous: moved);
    expect((await repository.load())!.presets, isEmpty);
  });

  test('equivalent preset names are rejected by the database', () async {
    EqualizerPreset preset(String id, String name) =>
        EqualizerPreset(id, name, standardBands);

    await expectLater(
      repository.save(
        EqualizerState(
          presets: [preset('a', 'Café'), preset('b', 'Cafe\u0301')],
        ),
      ),
      throwsA(isA<Exception>()),
    );
    expect(await repository.load(), isNull);
  });
}
