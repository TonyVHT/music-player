import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/equalizer_settings.dart';
import '../../../core/text/name_policy.dart';
import '../domain/equalizer_state.dart';
import 'built_in_presets.dart';

export '../domain/equalizer_state.dart';

final equalizerProvider = NotifierProvider<EqualizerController, EqualizerState>(
  EqualizerController.new,
);

/// What the engine applies; null while the equalizer is off.
final equalizerSettingsProvider = Provider<EqualizerSettings?>((ref) {
  final (isEnabled, preamp, bands) = ref.watch(
    equalizerProvider.select((s) => (s.eqEnabled, s.preamp, s.bands)),
  );
  return isEnabled ? (preamp: preamp, bands: bands) : null;
});

/// Presets the Listener can save (BR-09).
const maxCustomPresets = 20;

class EqualizerController extends Notifier<EqualizerState> {
  int _sequence = 0;
  @override
  EqualizerState build() => EqualizerState();

  /// Replaces the initial state with the one saved in an earlier run.
  void restore(EqualizerState saved) => state = saved;

  void setEnabled(bool isEnabled) =>
      state = state.copyWith(eqEnabled: isEnabled);

  void setBand(int index, double gain) =>
      tuneBand(index, state.bands[index].copyWith(gain: gain));

  /// Replaces one band, within the limits of the equalizer. Only the first
  /// and the last band can be shelves.
  void tuneBand(int index, EqualizerBand band) {
    final isEnd = index == 0 || index == state.bands.length - 1;
    final bands = [...state.bands];
    bands[index] = EqualizerBand(
      band.frequency.clamp(minBandFrequency, maxBandFrequency),
      gain: band.gain.clamp(-maxBandGain, maxBandGain),
      q: band.q.clamp(minBandQ, maxBandQ),
      isShelf: band.isShelf && isEnd,
    );
    state = state.copyWith(bands: bands, preset: '');
  }

  void setAutoPreamp(bool isAutomatic) =>
      state = state.copyWith(automaticPreamp: isAutomatic, preset: '');
  void setPreamp(double gain) => state = state.copyWith(
    manualPreamp: gain.clamp(minPreamp, 0),
    preset: '',
  );
  void resetEq() => state = state.copyWith(
    bands: standardBands,
    automaticPreamp: true,
    preset: '',
    beforeReset: state,
  );

  /// Brings back the sound, without the presets or the switch.
  void undoReset() {
    final before = state.beforeReset;
    if (before == null) return;
    final id = before.preset;
    final exists =
        builtInGains.containsKey(id) || state.presets.any((p) => p.id == id);
    state = state.copyWith(
      bands: before.bands,
      automaticPreamp: before.automaticPreamp,
      manualPreamp: before.manualPreamp,
      preset: exists ? id : '',
    );
  }

  void selectPreset(String id) {
    if (builtInGains[id] case final gains?) {
      state = state.copyWith(
        bands: standardBandsWith(gains),
        automaticPreamp: true,
        preset: id,
      );
    } else {
      final preset = state.presets.firstWhere((p) => p.id == id);
      state = state.copyWith(
        bands: preset.bands,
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
          state.bands,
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
              state.bands,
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
                p.bands,
                automatic: p.automatic,
                preamp: p.preamp,
              )
            : p,
      ),
    );
  }

  void deletePreset(String id) => state = state.copyWith(
    preset: state.preset == id ? '' : null,
    presets: state.presets.where((p) => p.id != id),
  );
}
