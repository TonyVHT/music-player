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
  final filters = _filtersOf(bands, sampleRate);
  return [
    for (final frequency in frequencies)
      _decibels(_powerAt(filters, _positionOf(frequency, sampleRate))),
  ];
}

List<_Filter> _filtersOf(List<EqualizerBand> bands, int sampleRate) => [
  for (final (index, band) in bands.indexed)
    if (band.gain != 0) _Filter(band, sampleRate, isFirst: index == 0),
];

/// See [_Filter.powerAt].
double _positionOf(double frequency, int sampleRate) {
  final sine = sin(pi * frequency / sampleRate);
  return sine * sine;
}

double _powerAt(List<_Filter> filters, double position) {
  var power = 1.0;
  for (final filter in filters) {
    power *= filter.powerAt(position);
  }
  return power;
}

double _decibels(double power) => 10 * log(power) / ln10;

/// Close enough together to find the narrowest peak that the bands allow.
final _searchedPositions = [
  for (final rate in equalizerRates)
    [
      for (final frequency in audibleFrequencies(1000))
        _positionOf(frequency, rate),
    ],
];

/// The attenuation that leaves room for the highest point of the curve, so
/// that boosted audio does not depend on the limiter (BR-12). It is the same
/// for every file: the one that the least favorable rate needs.
///
/// Bands that only cut need it too, since a narrow shelf overshoots.
double automaticPreampOf(List<EqualizerBand> bands) {
  if (bands.every((band) => band.gain == 0)) return 0;
  // Runs for every movement of a slider.
  var power = 0.0;
  for (final (index, rate) in equalizerRates.indexed) {
    final filters = _filtersOf(bands, rate);
    for (final position in _searchedPositions[index]) {
      power = max(power, _powerAt(filters, position));
    }
    for (final band in bands) {
      power = max(power, _powerAt(filters, _positionOf(band.frequency, rate)));
    }
  }
  final highest = _decibels(power);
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

  _Filter._(List<double> numerator, List<double> denominator)
    : _numerator = _powerOf(numerator),
      _denominator = _powerOf(denominator);

  final _Power _numerator, _denominator;

  /// How much the filter multiplies the power of the frequency at [position],
  /// the squared sine of half its angle. This form stays exact for the lowest
  /// frequencies.
  double powerAt(double position) =>
      (_numerator.constant +
          position * (_numerator.linear + position * _numerator.quadratic)) /
      (_denominator.constant +
          position * (_denominator.linear + position * _denominator.quadratic));

  static _Power _powerOf(List<double> coefficients) {
    final [first, second, third] = coefficients;
    final sum = first + second + third, product = 4 * first * third;
    return (
      constant: sum * sum,
      linear: -4 * (product + second * (first + third)),
      quadratic: 4 * product,
    );
  }
}

/// The power of a polynomial as a function of the position.
typedef _Power = ({double constant, double linear, double quadratic});
