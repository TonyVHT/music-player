import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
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
      bands: _decodeBands(row.gains, row.tuning),
      automaticPreamp: row.automaticPreamp,
      manualPreamp: row.manualPreamp,
      preset: row.preset,
      presets: List.unmodifiable([
        for (final preset in presets)
          EqualizerPreset(
            preset.id,
            preset.name,
            _decodeBands(preset.gains, preset.tuning),
            automatic: preset.automaticPreamp,
            preamp: preset.manualPreamp,
          ),
      ]),
    );
  });

  @override
  Future<void> save(EqualizerState next, {EqualizerState? previous}) =>
      _database.transaction(() async {
        await _database
            .into(_database.equalizer)
            .insertOnConflictUpdate(
              EqualizerRow(
                id: 1,
                enabled: next.eqEnabled,
                gains: _encodeGains(next.bands),
                tuning: _encodeTuning(next.bands),
                automaticPreamp: next.automaticPreamp,
                manualPreamp: next.manualPreamp,
                preset: next.preset,
              ),
            );
        if (identical(next.presets, previous?.presets)) return;
        await _database.delete(_database.equalizerPresets).go();
        await _database.batch(
          (batch) => batch.insertAll(_database.equalizerPresets, [
            for (final (position, preset) in next.presets.indexed)
              EqualizerPresetRow(
                id: preset.id,
                position: position,
                name: preset.name,
                nameKey: identityKey(preset.name),
                gains: _encodeGains(preset.bands),
                tuning: _encodeTuning(preset.bands),
                automaticPreamp: preset.automatic,
                manualPreamp: preset.preamp,
              ),
          ]),
        );
      });

  static String _encodeGains(List<EqualizerBand> bands) =>
      jsonEncode([for (final band in bands) band.gain]);

  static String? _encodeTuning(List<EqualizerBand> bands) {
    final isStandard = bands.indexed.every(
      (item) => item.$2 == standardBands[item.$1].copyWith(gain: item.$2.gain),
    );
    if (isStandard) return null;
    return jsonEncode([
      for (final band in bands) [band.frequency, band.q, band.isShelf],
    ]);
  }

  static List<EqualizerBand> _decodeBands(String gains, String? tuning) {
    final bands = standardBandsWith([
      for (final gain in jsonDecode(gains) as List<Object?>)
        (gain! as num).toDouble(),
    ]);
    if (tuning == null) return bands;
    return List.unmodifiable([
      for (final (index, item) in (jsonDecode(tuning) as List<Object?>).indexed)
        if (item case [final num frequency, final num q, final bool isShelf])
          EqualizerBand(
            frequency.toDouble(),
            gain: bands[index].gain,
            q: q.toDouble(),
            isShelf: isShelf,
          )
        else
          throw FormatException('Invalid equalizer band', item),
    ]);
  }
}
