import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/audio/equalizer_settings.dart';
import 'package:musixflow/features/equalizer/application/built_in_presets.dart';
import 'package:musixflow/features/equalizer/application/equalizer_controller.dart';
import 'package:musixflow/features/equalizer/domain/equalizer_response.dart';

import '../../../../support/equalizer_fixture.dart';

void main() {
  late ProviderContainer container;
  late EqualizerController equalizer;
  setUp(() {
    container = ProviderContainer();
    equalizer = container.read(equalizerProvider.notifier);
  });
  tearDown(() => container.dispose());

  test('built-in presets contain ten bands and select automatic preamp', () {
    // Independent expectations from docs/architecture.md, not the runtime table.
    const expected = {
      'flat': [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      'Rock': [4, 3, 2, 0, -2, -1, 1, 3, 4, 3],
      'Pop': [-1, 1, 2, 3, 2, 0, -1, -1, 1, 2],
      'Jazz': [3, 2, 1, 0, -1, 0, 1, 2, 3, 2],
      'classical': [2, 1, 0, 0, -1, -1, 0, 1, 2, 3],
      'Electronic': [5, 4, 2, 0, -2, -1, 1, 2, 4, 4],
      'Hip-hop': [5, 4, 3, 1, 0, -1, 0, 1, 2, 1],
      'bassBoost': [6, 5, 4, 2, 0, 0, 0, 0, 0, 0],
      'trebleBoost': [0, 0, 0, 0, 0, 1, 2, 4, 5, 6],
      'vocal': [-3, -2, -1, 0, 2, 4, 4, 2, 0, -2],
    };
    expect(builtInGains, expected);
    for (final id in expected.keys) {
      equalizer.selectPreset(id);
      final state = container.read(equalizerProvider);
      expect(state.bands.gains, hasLength(10));
      expect(state.bands.gains, expected[id]);
      expect(state.automaticPreamp, isTrue);
      expect(state.preset, id);
      expect(state.eqEnabled, isFalse);
    }
  });

  test(
    'automatic preamp compensates boost and renders zero without a minus',
    () {
      expect(
        container.read(equalizerProvider).preamp.toStringAsFixed(1),
        '0.0',
      );
      equalizer.setBand(0, 6);
      expect(container.read(equalizerProvider).preamp, -6);
      equalizer.setAutoPreamp(false);
      equalizer.setPreamp(-3);
      expect(container.read(equalizerProvider).preamp, -3);
      equalizer.setPreamp(-0.0);
      expect(
        container.read(equalizerProvider).preamp.toStringAsFixed(1),
        '0.0',
      );
    },
  );

  test('automatic preamp follows the curve, where close bands add up', () {
    equalizer
      ..setBand(4, 6)
      ..setBand(5, 6)
      ..setBand(6, 6);
    expect(container.read(equalizerProvider).preamp, inInclusiveRange(-9, -7));
    equalizer
      ..setBand(4, -12)
      ..setBand(6, -12);
    expect(container.read(equalizerProvider).preamp, greaterThan(-6));
  });

  test('automatic preamp covers the peak of a shelf that only cuts', () {
    const shelf = EqualizerBand(1000, gain: -12, q: 10, isShelf: true);
    equalizer.tuneBand(0, shelf);
    expect(container.read(equalizerProvider).preamp, -17.6);
    equalizer.tuneBand(0, shelf.copyWith(gain: 12));
    expect(container.read(equalizerProvider).preamp, -29.6);
    equalizer.tuneBand(0, shelf.copyWith(q: EqualizerBand.shelfQ));
    expect(container.read(equalizerProvider).preamp, 0);
  });

  test('automatic preamp is enough for files of any rate', () {
    for (final index in [8, 9]) {
      equalizer.tuneBand(index, standardBands[index].copyWith(gain: 12, q: .5));
    }
    final state = container.read(equalizerProvider);
    for (final rate in equalizerRates) {
      final highest = equalizerResponse(
        state.bands,
        audibleFrequencies(5000),
        sampleRate: rate,
      ).reduce(max);
      expect(highest + state.preamp, lessThan(.02), reason: '$rate Hz');
    }
  });

  test('a tuned band stays within the limits', () {
    equalizer.tuneBand(
      0,
      const EqualizerBand(1, gain: -40, q: 99, isShelf: true),
    );
    equalizer.tuneBand(1, const EqualizerBand(90000, q: 0, isShelf: true));
    equalizer
      ..setAutoPreamp(false)
      ..setPreamp(-80);
    final state = container.read(equalizerProvider);
    expect(
      state.bands[0],
      const EqualizerBand(20, gain: -12, q: 10, isShelf: true),
    );
    expect(state.bands[1], const EqualizerBand(20000, q: .3));
    expect(state.manualPreamp, -24);
  });

  test('a preset restores the tuning of its bands', () {
    const tuned = EqualizerBand(105, gain: 5.5, q: .71, isShelf: true);
    equalizer
      ..tuneBand(0, tuned)
      ..savePreset('Headphones');
    final id = container.read(equalizerProvider).preset;
    equalizer.selectPreset('Rock');
    expect(container.read(equalizerProvider).bands[0].frequency, 31);
    equalizer.selectPreset(id);
    expect(container.read(equalizerProvider).bands[0], tuned);
  });

  test('the engine receives settings only while the equalizer is on', () {
    equalizer.setBand(0, 6);
    expect(container.read(equalizerSettingsProvider), isNull);
    equalizer.setEnabled(true);
    final settings = container.read(equalizerSettingsProvider)!;
    expect(settings.preamp, -6);
    expect(settings.bands.first.gain, 6);
  });

  test('renaming a preset does not reapply engine settings', () async {
    equalizer
      ..setEnabled(true)
      ..savePreset('Bass');
    final id = container.read(equalizerProvider).preset;
    final changes = <EqualizerSettings?>[];
    container.listen(equalizerSettingsProvider, (_, next) => changes.add(next));

    equalizer.renamePreset(id, 'Headphones');
    await container.pump();
    expect(changes, isEmpty);

    equalizer.setBand(0, 6);
    await container.pump();
    expect(changes, hasLength(1));
    expect(changes.single!.bands.first.gain, 6);
  });

  test('custom preset snapshots restore bands and manual preamp', () {
    equalizer.setEnabled(true);
    equalizer.setBand(0, 6);
    equalizer.setAutoPreamp(false);
    equalizer.setPreamp(-8);
    expect(equalizer.savePreset('Bass'), isTrue);
    final preset = container.read(equalizerProvider).presets.single;
    equalizer.setBand(0, 1);
    equalizer.selectPreset('flat');
    equalizer.selectPreset(preset.id);
    final state = container.read(equalizerProvider);
    expect(state.bands.gains.first, 6);
    expect(state.automaticPreamp, isFalse);
    expect(state.preamp, -8);
    expect(state.eqEnabled, isTrue);
    expect(() => preset.bands.clear(), throwsUnsupportedError);
    expect(() => state.presets.clear(), throwsUnsupportedError);
  });

  test('rename and update affect only the selected custom preset', () {
    equalizer.savePreset('First');
    final id = container.read(equalizerProvider).preset;
    equalizer.savePreset('Second');
    equalizer.setBand(1, 3);
    equalizer.updatePreset(id);
    equalizer.renamePreset(id, 'Renamed');
    final presets = container.read(equalizerProvider).presets;
    expect(presets.first.name, 'Renamed');
    expect(presets.first.bands.gains[1], 3);
    expect(presets.last.name, 'Second');
    expect(presets.last.bands.gains[1], 0);
    equalizer.deletePreset(presets.last.id);
    expect(container.read(equalizerProvider).preset, id);
    equalizer.deletePreset(id);
    expect(container.read(equalizerProvider).preset, isEmpty);
    expect(container.read(equalizerProvider).bands.gains[1], 3);
  });

  test('capacity rejects a twenty-first preset without changing state', () {
    for (var i = 0; i < 20; i++) {
      expect(equalizer.savePreset('Preset $i'), isTrue);
    }
    final before = container.read(equalizerProvider);
    expect(equalizer.savePreset('Overflow'), isFalse);
    expect(identical(container.read(equalizerProvider), before), isTrue);
  });

  test(
    'reset preserves saved presets and bypass while clearing adjustments',
    () {
      equalizer.setEnabled(true);
      equalizer.setBand(0, 6);
      equalizer.savePreset('Keep');
      equalizer.setAutoPreamp(false);
      equalizer.setPreamp(-4);
      equalizer.resetEq();
      final state = container.read(equalizerProvider);
      expect(state.bands.gains, List.filled(10, 0));
      expect(state.automaticPreamp, isTrue);
      expect(state.preset, isEmpty);
      expect(state.presets.single.bands.gains.first, 6);
      expect(state.eqEnabled, isTrue);
    },
  );
}
