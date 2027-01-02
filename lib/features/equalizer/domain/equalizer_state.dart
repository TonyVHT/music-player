import '../../../core/audio/equalizer_settings.dart';
import 'equalizer_response.dart';

export '../../../core/audio/equalizer_settings.dart' show EqualizerBand;

/// Limits of the adjustments (BR-10, BR-12), in decibels and hertz.
const maxBandGain = 12.0;
const minPreamp = -24.0;
const minBandFrequency = 20.0, maxBandFrequency = 20000.0;
const minBandQ = .3, maxBandQ = 10.0;

const standardBands = [
  EqualizerBand(31),
  EqualizerBand(62),
  EqualizerBand(125),
  EqualizerBand(250),
  EqualizerBand(500),
  EqualizerBand(1000),
  EqualizerBand(2000),
  EqualizerBand(4000),
  EqualizerBand(8000),
  EqualizerBand(16000),
];

/// The standard bands with [gains], one for each.
List<EqualizerBand> standardBandsWith(List<double> gains) => List.unmodifiable([
  for (final (index, band) in standardBands.indexed)
    band.copyWith(gain: gains[index]),
]);

class EqualizerPreset {
  EqualizerPreset(
    this.id,
    this.name,
    Iterable<EqualizerBand> bands, {
    this.automatic = true,
    this.preamp = 0,
  }) : bands = List.unmodifiable(bands);

  final String id, name;
  final List<EqualizerBand> bands;
  final bool automatic;
  final double preamp;
}

class EqualizerState {
  EqualizerState({
    bool eqEnabled = false,
    Iterable<EqualizerBand> bands = standardBands,
    bool automaticPreamp = true,
    double manualPreamp = 0,
    String preset = 'flat',
    Iterable<EqualizerPreset> presets = const [],
  }) : this._(
         eqEnabled: eqEnabled,
         bands: List.unmodifiable(bands),
         automaticPreamp: automaticPreamp,
         manualPreamp: manualPreamp,
         preset: preset,
         presets: List.unmodifiable(presets),
         beforeReset: null,
       );

  EqualizerState._({
    required this.eqEnabled,
    required this.bands,
    required this.automaticPreamp,
    required this.manualPreamp,
    required this.preset,
    required this.presets,
    required this.beforeReset,
  });
  final bool eqEnabled, automaticPreamp;
  final List<EqualizerBand> bands;
  final double manualPreamp;
  final String preset;
  final List<EqualizerPreset> presets;

  /// The adjustment that a reset replaced, until the sound changes again. It is
  /// not stored.
  final EqualizerState? beforeReset;

  /// Computed once per snapshot; band changes create a new state.
  late final double preamp = automaticPreamp
      ? automaticPreampOf(bands)
      : (manualPreamp == 0 ? 0 : manualPreamp);

  /// Every change of the sound also passes its [preset].
  EqualizerState copyWith({
    bool? eqEnabled,
    Iterable<EqualizerBand>? bands,
    bool? automaticPreamp,
    double? manualPreamp,
    String? preset,
    Iterable<EqualizerPreset>? presets,
    EqualizerState? beforeReset,
  }) => EqualizerState._(
    eqEnabled: eqEnabled ?? this.eqEnabled,
    bands: bands == null ? this.bands : List.unmodifiable(bands),
    automaticPreamp: automaticPreamp ?? this.automaticPreamp,
    manualPreamp: manualPreamp ?? this.manualPreamp,
    preset: preset ?? this.preset,
    presets: presets == null ? this.presets : List.unmodifiable(presets),
    beforeReset: preset == null ? this.beforeReset : beforeReset,
  );
}
