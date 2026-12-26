import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/music/music_models.dart';
import '../../../core/text/name_policy.dart';
import 'built_in_presets.dart';

final equalizerProvider = NotifierProvider<EqualizerController, EqualizerState>(
  EqualizerController.new,
);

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

class EqualizerController extends Notifier<EqualizerState> {
  int _sequence = 0;
  @override
  EqualizerState build() => const EqualizerState();
  void toggleEq(bool value) => state = state.copyWith(eqEnabled: value);
  void setBand(int index, double value) {
    final gains = [...state.gains];
    gains[index] = value;
    state = state.copyWith(gains: gains, preset: '');
  }

  void setAutoPreamp(bool value) =>
      state = state.copyWith(automaticPreamp: value, preset: '');
  void setPreamp(double value) =>
      state = state.copyWith(manualPreamp: value, preset: '');
  void resetEq() => state = state.copyWith(
    gains: List.filled(10, 0),
    automaticPreamp: true,
    preset: '',
  );

  void selectPreset(String id) {
    if (builtInGains.containsKey(id)) {
      state = state.copyWith(
        gains: builtInGains[id],
        automaticPreamp: true,
        preset: id,
      );
    } else {
      final preset = state.presets.firstWhere((p) => p.id == id);
      state = state.copyWith(
        gains: preset.gains,
        preset: id,
        automaticPreamp: preset.automatic,
        manualPreamp: preset.preamp,
      );
    }
  }

  bool savePreset(String name) {
    if (state.presets.length >= 20) return false;
    final displayName = validatedName(
      name,
      existingNames: state.presets.map((p) => p.name),
    );
    final id = 'preset${++_sequence}';
    state = state.copyWith(
      preset: id,
      presets: [
        ...state.presets,
        EqualizerPreset(
          id,
          displayName,
          state.gains,
          automatic: state.automaticPreamp,
          preamp: state.manualPreamp,
        ),
      ],
    );
    return true;
  }

  void updatePreset(String id) => state = state.copyWith(
    preset: id,
    presets: state.presets.map(
      (p) => p.id == id
          ? EqualizerPreset(
              id,
              p.name,
              state.gains,
              automatic: state.automaticPreamp,
              preamp: state.manualPreamp,
            )
          : p,
    ),
  );
  void renamePreset(String id, String name) {
    final displayName = validatedName(
      name,
      existingNames: state.presets.where((p) => p.id != id).map((p) => p.name),
    );
    state = state.copyWith(
      presets: state.presets.map(
        (p) => p.id == id
            ? EqualizerPreset(
                id,
                displayName,
                p.gains,
                automatic: p.automatic,
                preamp: p.preamp,
              )
            : p,
      ),
    );
  }

  void deletePreset(String id) => state = state.copyWith(
    preset: state.preset == id ? '' : state.preset,
    presets: state.presets.where((p) => p.id != id),
  );
}
