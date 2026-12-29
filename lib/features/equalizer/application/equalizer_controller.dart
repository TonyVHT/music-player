import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/music/music_models.dart';
import '../../../core/text/name_policy.dart';
import '../domain/equalizer_state.dart';
import 'built_in_presets.dart';

export '../domain/equalizer_state.dart';

final equalizerProvider = NotifierProvider<EqualizerController, EqualizerState>(
  EqualizerController.new,
);

/// Presets the Listener can save (BR-09).
const maxCustomPresets = 20;

class EqualizerController extends Notifier<EqualizerState> {
  int _sequence = 0;
  @override
  EqualizerState build() => const EqualizerState();

  /// Replaces the initial state with the one saved in an earlier run.
  void restore(EqualizerState saved) => state = saved;

  void setEnabled(bool isEnabled) =>
      state = state.copyWith(eqEnabled: isEnabled);

  void setBand(int index, double gain) {
    final gains = [...state.gains];
    gains[index] = gain;
    state = state.copyWith(gains: gains, preset: '');
  }

  void setAutoPreamp(bool isAutomatic) =>
      state = state.copyWith(automaticPreamp: isAutomatic, preset: '');
  void setPreamp(double gain) =>
      state = state.copyWith(manualPreamp: gain, preset: '');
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

  /// Returns false when [maxCustomPresets] are already saved.
  bool savePreset(String name) {
    if (state.presets.length >= maxCustomPresets) return false;
    final displayName = validatedName(
      name,
      existingNames: state.presets.map((p) => p.name),
    );
    String id;
    do {
      id = 'preset${++_sequence}';
    } while (state.presets.any((preset) => preset.id == id));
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
