import 'equalizer_state.dart';

abstract interface class EqualizerRepository {
  /// The saved state, or null on first launch.
  Future<EqualizerState?> load();

  /// Presets are stored only if they differ from those of [previous], which is
  /// what the repository holds.
  Future<void> save(EqualizerState next, {EqualizerState? previous});
}
