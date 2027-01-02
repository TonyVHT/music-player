import 'dart:math';

import 'package:mpv_audio_kit/mpv_audio_kit.dart' as mpv;

import 'equalizer_settings.dart';

/// The equalizer of the engine (BR-12).
///
/// Every filter stays in the chain while the equalizer has been used, because
/// adding or removing one interrupts the audio. A band without gain and a
/// bypassed equalizer are filters that leave the signal as it is.
class MpvEqualizer {
  MpvEqualizer(this._player);

  final mpv.PlayerApi _player;

  /// What the engine runs; null without filters.
  _Chain? _applied;
  _Chain? _target;
  int _generation = 0;

  /// New filters accept changes once they have processed some audio, which
  /// arrives in blocks of up to 93 ms.
  Future<void>? _ready;

  /// Reaches [settings] in small steps, since a jump would be heard as a click.
  Future<void> change(EqualizerSettings? settings) async {
    final generation = ++_generation;
    final target = settings == null ? null : _Chain(settings);
    _target = target;
    if (_applied == null) {
      if (target == null) return;
      _ready = _run(target.bypassed)
          .then((_) => Future<void>.delayed(const Duration(milliseconds: 150)));
    }
    await _ready;
    final start = _applied;
    if (generation != _generation || start == null) return;
    const steps = 10;
    for (var step = 1; step <= steps; step++) {
      await _run(start.towards(target ?? start.bypassed, step / steps));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      if (generation != _generation) return;
    }
  }

  /// Finishes the last change at once, for a moment without audio. A bypassed
  /// equalizer leaves the engine here.
  Future<void> finish() async {
    _generation++;
    _ready = null;
    if (_target case final target?) return _run(target);
    if (_applied == null) return;
    _applied = null;
    await _player.setAudioEffects(const []);
  }

  void cancel() => _generation++;

  Future<void> _run(_Chain chain) async {
    _applied = chain;
    try {
      await _player.setAudioEffects(chain.effects);
    } on mpv.PlayerException {
      // A newer change may already have replaced this one.
      if (identical(_applied, chain)) _applied = null;
      rethrow;
    }
  }
}

typedef _Filter = ({double frequency, double gain, double q});

class _Chain {
  /// A shelf has a filter of its own, so that choosing it is one more smooth
  /// change of gain.
  factory _Chain(EqualizerSettings settings) {
    final bands = settings.bands;
    _Filter filter(EqualizerBand band, {required bool isUsed}) =>
        (frequency: band.frequency, gain: isUsed ? band.gain : 0, q: band.q);
    return _Chain._(
      preamp: settings.preamp,
      ceiling: _limiterCeiling,
      lowShelf: filter(bands.first, isUsed: bands.first.isShelf),
      peaks: [for (final band in bands) filter(band, isUsed: !band.isShelf)],
      highShelf: filter(bands.last, isUsed: bands.last.isShelf),
    );
  }

  _Chain._({
    required this.preamp,
    required this.ceiling,
    required this.lowShelf,
    required this.peaks,
    required this.highShelf,
  });

  /// Just below -1 dBFS.
  static const _limiterCeiling = .891;

  final double preamp, ceiling;
  final _Filter lowShelf, highShelf;
  final List<_Filter> peaks;

  _Chain get bypassed {
    _Filter flat(_Filter filter) =>
        (frequency: filter.frequency, gain: 0, q: filter.q);
    return _Chain._(
      preamp: 0,
      ceiling: 1,
      lowShelf: flat(lowShelf),
      peaks: peaks.map(flat).toList(),
      highShelf: flat(highShelf),
    );
  }

  _Chain towards(_Chain end, double progress) {
    if (progress == 1) return end;
    double linear(double from, double to) => from + (to - from) * progress;
    double geometric(double from, double to) =>
        from * pow(to / from, progress).toDouble();
    _Filter between(_Filter from, _Filter to) => (
      frequency: geometric(from.frequency, to.frequency),
      gain: linear(from.gain, to.gain),
      q: geometric(from.q, to.q),
    );
    return _Chain._(
      preamp: linear(preamp, end.preamp),
      ceiling: linear(ceiling, end.ceiling),
      lowShelf: between(lowShelf, end.lowShelf),
      peaks: [
        for (final (index, peak) in peaks.indexed)
          between(peak, end.peaks[index]),
      ],
      highShelf: between(highShelf, end.highShelf),
    );
  }

  /// The filters keep their default structure, direct form I, because it
  /// changes with the least noise.
  List<mpv.AudioEffect> get effects => [
    // Keeps the rate of the file, or the closest one that holds every band.
    mpv.AformatEffect(
      sampleFmts: 'dblp',
      sampleRates: equalizerRates.join('|'),
    ),
    // A shelf from 1 Hz is an even gain for all audible frequencies and,
    // unlike a plain gain, changes without a step in the signal.
    mpv.HighshelfEffect(frequency: 1, poles: 1, gain: preamp),
    mpv.LowshelfEffect(
      frequency: lowShelf.frequency,
      gain: lowShelf.gain,
      width: lowShelf.q,
    ),
    for (final peak in peaks)
      mpv.EqualizerEffect(
        frequency: peak.frequency,
        gain: peak.gain,
        width: peak.q,
      ),
    mpv.HighshelfEffect(
      frequency: highShelf.frequency,
      gain: highShelf.gain,
      width: highShelf.q,
    ),
    // The attack and release of BR-12 are the default ones, 5 and 50 ms.
    mpv.AlimiterEffect(limit: ceiling, level: false, latency: true),
  ];
}
