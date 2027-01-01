import 'dart:math';

import '../../../core/audio/equalizer_settings.dart';

/// [count] frequencies from 20 Hz to 20 kHz, evenly spaced to the ear.
List<double> audibleFrequencies(int count) => [
  for (var index = 0; index < count; index++)
    20 * pow(1000, index / (count - 1)).toDouble(),
];

/// The gain in decibels that [bands] add together at each frequency when the
/// engine works at [sampleRate], which changes the shape of the highest bands.
List<double> equalizerResponse(
  List<EqualizerBand> bands,
  List<double> frequencies, {
  required int sampleRate,
}) {
  final filters = [
    for (final (index, band) in bands.indexed)
      if (band.gain != 0) _Filter(band, sampleRate, isFirst: index == 0),
  ];
  return [
    for (final frequency in frequencies)
      _decibels(filters, pow(sin(pi * frequency / sampleRate), 2).toDouble()),
  ];
}

double _decibels(List<_Filter> filters, double position) {
  var power = 1.0;
  for (final filter in filters) {
    power *= filter.powerAt(position);
  }
  return 10 * log(power) / ln10;
}

/// Close enough together to find the narrowest peak that the bands allow.
final _searchedFrequencies = audibleFrequencies(1000);

/// The attenuation that leaves room for the highest point of the curve, so
/// that boosted audio does not depend on the limiter (BR-12). It is the same
/// for every file: the one that the least favorable rate needs.
///
/// Bands that only cut need it too, since a narrow shelf overshoots.
double automaticPreampOf(List<EqualizerBand> bands) {
  if (bands.every((band) => band.gain == 0)) return 0;
  final frequencies = [
    ..._searchedFrequencies,
    for (final band in bands) band.frequency,
  ];
  final highest = [
    for (final rate in equalizerRates)
      equalizerResponse(bands, frequencies, sampleRate: rate).reduce(max),
  ].reduce(max);
  // Up to .01 dB over is inaudible and does not deserve another tenth.
  final preamp = (highest * 10 - .1).ceil() / 10;
  return preamp <= 0 ? 0 : -preamp;
}

/// The digital filter that the engine runs for one band, from the "Cookbook
/// formulae for audio EQ biquad filter coefficients" by Robert
/// Bristow-Johnson.
class _Filter {
  factory _Filter(EqualizerBand band, int sampleRate, {required bool isFirst}) {
    final amplitude = pow(10, band.gain / 40).toDouble();
    final angle = 2 * pi * band.frequency / sampleRate;
    final alpha = sin(angle) / (2 * band.q);
    if (!band.isShelf) {
      return _Filter._(
        [1 + alpha * amplitude, -2 * cos(angle), 1 - alpha * amplitude],
        [1 + alpha / amplitude, -2 * cos(angle), 1 - alpha / amplitude],
      );
    }
    // A high shelf is a low shelf with the spectrum reversed.
    final cosine = isFirst ? cos(angle) : -cos(angle);
    final sign = isFirst ? 1 : -1;
    final sum = amplitude + 1, difference = amplitude - 1;
    final slope = 2 * sqrt(amplitude) * alpha;
    return _Filter._(
      [
        amplitude * (sum - difference * cosine + slope),
        sign * 2 * amplitude * (difference - sum * cosine),
        amplitude * (sum - difference * cosine - slope),
      ],
      [
        sum + difference * cosine + slope,
        sign * -2 * (difference + sum * cosine),
        sum + difference * cosine - slope,
      ],
    );
  }

  _Filter._(this._numerator, this._denominator);

  final List<double> _numerator, _denominator;

  /// How much the filter multiplies the power of the frequency at [position],
  /// the squared sine of half its angle. This form stays exact for the lowest
  /// frequencies.
  double powerAt(double position) =>
      _power(_numerator, position) / _power(_denominator, position);

  static double _power(List<double> coefficients, double position) {
    final [first, second, third] = coefficients;
    final sum = first + second + third;
    return sum * sum -
        4 *
            position *
            (4 * first * third * (1 - position) + second * (first + third));
  }
}
