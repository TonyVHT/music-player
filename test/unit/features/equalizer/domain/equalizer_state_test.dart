import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/features/equalizer/domain/equalizer_state.dart';

void main() {
  test('input mutations cannot change bands, presets, or cached preamp', () {
    final bands = [...standardBands];
    bands[0] = bands[0].copyWith(gain: 6);
    final preset = EqualizerPreset('bass', 'Bass', bands);
    final presets = [preset];
    final state = EqualizerState(bands: bands, presets: presets);
    expect(state.preamp, -6);

    bands[0] = bands[0].copyWith(gain: 12);
    presets.clear();

    expect(state.bands[0].gain, 6);
    expect(state.presets, [preset]);
    expect(state.preamp, -6);
  });

  test('state collections cannot be modified directly', () {
    final state = EqualizerState(bands: [...standardBands], presets: []);

    expect(
      () => state.bands[0] = const EqualizerBand(100),
      throwsUnsupportedError,
    );
    expect(() => state.presets.clear(), throwsUnsupportedError);
  });

  test('copied state snapshots replacement collections', () {
    final original = EqualizerState();
    final bands = [...standardBands];
    bands[0] = bands[0].copyWith(gain: 3);
    final preset = EqualizerPreset('bass', 'Bass', bands);
    final presets = [preset];
    final copy = original.copyWith(bands: bands, presets: presets);
    bands.clear();
    presets.clear();

    expect(original.preamp, 0);
    expect(original.presets, isEmpty);
    expect(copy.bands[0].gain, 3);
    expect(copy.preamp, -3);
    expect(copy.presets, [preset]);
    expect(() => copy.bands.clear(), throwsUnsupportedError);
    expect(() => copy.presets.clear(), throwsUnsupportedError);
  });
}
