import 'equalizer_state.dart';

abstract interface class EqualizerRepository {
  /// The saved state, or null on first launch.
  Future<EqualizerState?> load();
  Future<void> save(EqualizerState state);
}
