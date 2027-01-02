/// One filter of the equalizer.
class EqualizerBand {
  const EqualizerBand(
    this.frequency, {
    this.gain = 0,
    this.q = standardQ,
    this.isShelf = false,
  });

  /// Suits bands one octave apart.
  static const standardQ = 1.41;

  /// The steepest shelf that does not overshoot its gain.
  static const shelfQ = .71;

  /// Hertz and decibels.
  final double frequency, gain;

  /// The width of the band: a higher value affects fewer frequencies.
  final double q;

  /// Whether the gain extends to the end of the spectrum. Only the first and
  /// the last band can do it, downwards and upwards.
  final bool isShelf;

  EqualizerBand copyWith({
    double? frequency,
    double? gain,
    double? q,
    bool? isShelf,
  }) => EqualizerBand(
    frequency ?? this.frequency,
    gain: gain ?? this.gain,
    q: q ?? this.q,
    isShelf: isShelf ?? this.isShelf,
  );

  @override
  bool operator ==(Object other) =>
      other is EqualizerBand &&
      other.frequency == frequency &&
      other.gain == gain &&
      other.q == q &&
      other.isShelf == isShelf;

  @override
  int get hashCode => Object.hash(frequency, gain, q, isShelf);
}

/// The rates in hertz at which the equalizer can run, in ascending order. All
/// of them hold the highest band.
const equalizerRates = [
  44100,
  48000,
  64000,
  88200,
  96000,
  128000,
  176400,
  192000,
  352800,
  384000,
];

/// The rate at which the equalizer processes a file of [fileRate]: its own, or
/// the closest one.
int equalizerRateFor(int fileRate) => equalizerRates.reduce(
  (closest, rate) =>
      (rate - fileRate).abs() < (closest - fileRate).abs() ? rate : closest,
);

/// What the equalizer applies: the preamp in decibels, then the ten bands.
typedef EqualizerSettings = ({double preamp, List<EqualizerBand> bands});

/// Optional equalizer of an engine.
abstract interface class AudioEngineEqualizer {
  /// Applies [settings] to everything that plays from now on; null plays the
  /// audio unchanged. Changes during playback are smooth.
  Future<void> setEqualizer(EqualizerSettings? settings);

  /// The rate of [equalizerRates] for the open file, and the last one between
  /// files. Each subscriber receives the current value first, once known.
  Stream<int> get equalizerRate;
}
