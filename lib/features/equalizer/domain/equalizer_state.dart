import 'dart:math';

import '../../../core/music/music_models.dart';

class EqualizerState {
  const EqualizerState({
    this.eqEnabled = false,
    this.gains = const [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    this.automaticPreamp = true,
    this.manualPreamp = 0,
    this.preset = 'flat',
    this.presets = const [],
  });
  final bool eqEnabled, automaticPreamp;
  final List<double> gains;
  final double manualPreamp;
  final String preset;
  final List<EqualizerPreset> presets;
  double get preamp {
    if (!automaticPreamp) return manualPreamp == 0 ? 0 : manualPreamp;
    final boost = gains.fold<double>(0, max);
    return boost == 0 ? 0 : -boost;
  }

  EqualizerState copyWith({
    bool? eqEnabled,
    Iterable<double>? gains,
    bool? automaticPreamp,
    double? manualPreamp,
    String? preset,
    Iterable<EqualizerPreset>? presets,
  }) => EqualizerState(
    eqEnabled: eqEnabled ?? this.eqEnabled,
    gains: gains == null ? this.gains : List.unmodifiable(gains),
    automaticPreamp: automaticPreamp ?? this.automaticPreamp,
    manualPreamp: manualPreamp ?? this.manualPreamp,
    preset: preset ?? this.preset,
    presets: presets == null ? this.presets : List.unmodifiable(presets),
  );
}
