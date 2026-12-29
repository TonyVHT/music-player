import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/features/equalizer/application/built_in_presets.dart';
import 'package:musixflow/features/equalizer/application/equalizer_controller.dart';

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
      expect(state.gains, hasLength(10));
      expect(state.gains, expected[id]);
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
      equalizer.setBand(1, -12);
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
    expect(state.gains.first, 6);
    expect(state.automaticPreamp, isFalse);
    expect(state.preamp, -8);
    expect(state.eqEnabled, isTrue);
    expect(() => preset.gains.clear(), throwsUnsupportedError);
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
    expect(presets.first.gains[1], 3);
    expect(presets.last.name, 'Second');
    expect(presets.last.gains[1], 0);
    equalizer.deletePreset(presets.last.id);
    expect(container.read(equalizerProvider).preset, id);
    equalizer.deletePreset(id);
    expect(container.read(equalizerProvider).preset, isEmpty);
    expect(container.read(equalizerProvider).gains[1], 3);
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
      expect(state.gains, List.filled(10, 0));
      expect(state.automaticPreamp, isTrue);
      expect(state.preset, isEmpty);
      expect(state.presets.single.gains.first, 6);
      expect(state.eqEnabled, isTrue);
    },
  );
}
