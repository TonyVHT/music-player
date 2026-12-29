import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/music/music_models.dart';
import '../../../../core/text/text_normalization.dart';
import '../../domain/equalizer_repository.dart';
import '../../domain/equalizer_state.dart';

class DriftEqualizerRepository implements EqualizerRepository {
  const DriftEqualizerRepository(this._database);
  final AppDatabase _database;

  @override
  Future<EqualizerState?> load() => _database.transaction(() async {
    final row = await _database.select(_database.equalizer).getSingleOrNull();
    if (row == null) return null;
    final presets = await (_database.select(
      _database.equalizerPresets,
    )..orderBy([(preset) => OrderingTerm.asc(preset.position)])).get();
    return EqualizerState(
      eqEnabled: row.enabled,
      gains: _decodeGains(row.gains),
      automaticPreamp: row.automaticPreamp,
      manualPreamp: row.manualPreamp,
      preset: row.preset,
      presets: List.unmodifiable([
        for (final preset in presets)
          EqualizerPreset(
            preset.id,
            preset.name,
            _decodeGains(preset.gains),
            automatic: preset.automaticPreamp,
            preamp: preset.manualPreamp,
          ),
      ]),
    );
  });

  @override
  Future<void> save(EqualizerState state) => _database.transaction(() async {
    await _database
        .into(_database.equalizer)
        .insertOnConflictUpdate(
          EqualizerRow(
            id: 1,
            enabled: state.eqEnabled,
            gains: jsonEncode(state.gains),
            automaticPreamp: state.automaticPreamp,
            manualPreamp: state.manualPreamp,
            preset: state.preset,
          ),
        );
    await _database.delete(_database.equalizerPresets).go();
    await _database.batch(
      (batch) => batch.insertAll(_database.equalizerPresets, [
        for (final (position, preset) in state.presets.indexed)
          EqualizerPresetRow(
            id: preset.id,
            position: position,
            name: preset.name,
            nameKey: identityKey(preset.name),
            gains: jsonEncode(preset.gains),
            automaticPreamp: preset.automatic,
            manualPreamp: preset.preamp,
          ),
      ]),
    );
  });

  static List<double> _decodeGains(String gains) => List.unmodifiable([
    for (final gain in jsonDecode(gains) as List<Object?>)
      (gain! as num).toDouble(),
  ]);
}
