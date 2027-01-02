import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/audio/equalizer_settings.dart';
import 'package:musixflow/features/equalizer/application/built_in_presets.dart';
import 'package:musixflow/features/equalizer/domain/equalizer_response.dart';
import 'package:musixflow/features/equalizer/domain/equalizer_state.dart';

import '../../../support/engine_recording.dart';

/// These tests run the bundled engine and measure the audio it produces.
void main() {
  late RecordedEngine recorded;
  setUp(() async => recorded = await RecordedEngine.start());
  tearDown(() => recorded.dispose());

  /// The level of [frequency] in the response to an impulse.
  double levelAt(Float32List output, double frequency, int rate) {
    var real = 0.0, imaginary = 0.0;
    for (var frame = 0; frame < output.length ~/ 2; frame++) {
      final angle = 2 * pi * frequency * frame / rate;
      real += output[frame * 2] * cos(angle);
      imaginary += output[frame * 2] * sin(angle);
    }
    return decibels(sqrt(real * real + imaginary * imaginary) / _impulse);
  }

  const shaped = [
    EqualizerBand(105, gain: 5.5, q: .71, isShelf: true),
    EqualizerBand(62, gain: -3, q: 2.3),
    EqualizerBand(125),
    EqualizerBand(250, gain: 2, q: .5),
    EqualizerBand(500),
    EqualizerBand(1450, gain: -6.3, q: 3.12),
    EqualizerBand(2000),
    EqualizerBand(4000, gain: 4.1, q: 1.9),
    EqualizerBand(8000),
    EqualizerBand(9000, gain: -4.7, q: .71, isShelf: true),
  ];
  final treble = [...shaped.take(9), const EqualizerBand(16000, gain: 12)];
  for (final (name, bands) in [
    ('Rock', standardBandsWith(builtInGains['Rock']!)),
    ('a parametric curve', shaped),
  ]) {
    test('the engine produces the curve shown for $name', () async {
      final (output, rate) = await recorded.record(
        _impulseAt(48000),
        sampleRate: 48000,
        settings: (preamp: -9, bands: bands),
      );
      expect(rate, 48000);
      final frequencies = audibleFrequencies(40);
      final expected = equalizerResponse(bands, frequencies, sampleRate: rate);
      for (final (index, frequency) in frequencies.indexed) {
        expect(
          levelAt(output, frequency, rate),
          closeTo(expected[index] - 9, .06),
          reason: '$frequency Hz',
        );
      }
    });
  }

  for (final rate in [44100, 96000, 192000]) {
    test('the curve matches a $rate Hz file up to 20 kHz', () async {
      final (output, outputRate) = await recorded.record(
        _impulseAt(rate),
        sampleRate: rate,
        settings: (preamp: -13, bands: treble),
      );
      expect(outputRate, rate);
      const frequencies = [50.0, 1450.0, 4000.0, 10000.0, 16000.0, 20000.0];
      final expected = equalizerResponse(treble, frequencies, sampleRate: rate);
      for (final (index, frequency) in frequencies.indexed) {
        expect(
          levelAt(output, frequency, rate),
          closeTo(expected[index] - 13, .15),
          reason: '$frequency Hz',
        );
      }
    });
  }

  for (final fileRate in [11025, 64000, 96000, 128000]) {
    test('the engine retains the rate it used for $fileRate Hz', () async {
      final (_, outputRate) = await recorded.record(
        _impulseAt(fileRate),
        sampleRate: fileRate,
        settings: (preamp: 0, bands: shaped),
      );
      expect(recorded.equalizerRate, outputRate);
      expect(outputRate, max(fileRate, 44100), reason: 'never lowered');
    });
  }

  test('the automatic preamp holds the peak of a shelf that cuts', () async {
    final bands = [
      const EqualizerBand(1000, gain: -12, q: 10, isShelf: true),
      ...standardBands.skip(1),
    ];
    final preamp = automaticPreampOf(bands);
    final (output, rate) = await recorded.record(
      _impulseAt(48000),
      sampleRate: 48000,
      settings: (preamp: preamp, bands: bands),
    );
    final highest = [
      for (final frequency in audibleFrequencies(300))
        levelAt(output, frequency, rate),
    ].reduce(max);
    expect(highest, inInclusiveRange(-.3, .05));
  });

  test('a file too slow for the highest bands still plays', () async {
    final (output, rate) = await recorded.record(
      _impulseAt(11025),
      sampleRate: 11025,
      settings: (preamp: 0, bands: standardBandsWith(List.filled(10, 1))),
    );
    expect(rate, 44100);
    expect(output, isNotEmpty);
  });

  test('no sample exceeds -1 dBFS, however large the boost', () async {
    final random = Random(1);
    final (output, _) = await recorded.record(
      [for (var i = 0; i < 96000; i++) random.nextDouble() * 2 - 1],
      sampleRate: 48000,
      settings: (preamp: 0, bands: standardBandsWith(List.filled(10, 12))),
    );
    final peak = output.fold<double>(0, (peak, s) => max(peak, s.abs()));
    expect(decibels(peak), lessThanOrEqualTo(-1));
    expect(decibels(peak), greaterThan(-1.1));
  });

  test('a loud surround file does not clip in stereo', () async {
    final (output, _) = await recorded.record(
      [for (var i = 0; i < 48000; i++) .9 * sin(2 * pi * 440 * i / 48000)],
      sampleRate: 48000,
      channels: 6,
    );
    final peak = output.fold<double>(0, (peak, s) => max(peak, s.abs()));
    expect(peak, inInclusiveRange(.5, 1));
  });

  test('without the equalizer the engine changes no sample', () async {
    final random = Random(2);
    final input = [
      for (var i = 0; i < 48000; i++)
        (random.nextInt(1 << 24) >> 1) / (1 << 23),
    ];
    final (output, rate) = await recorded.record(input, sampleRate: 192000);
    expect(rate, 192000);
    expect(output.length, input.length * 2);
    for (final (index, sample) in input.indexed) {
      expect(output[index * 2], sample);
    }
  });

  group('while playing', () {
    const low = .2, high = .04;

    /// Two tones, whose third difference stays low unless the signal breaks.
    final tones = [
      for (var i = 0; i < 48000 * 8; i++)
        low * sin(2 * pi * 60 * i / 48000) +
            high * sin(2 * pi * 440 * i / 48000),
    ];
    late double roughness, peak;
    late StreamSubscription<void> subscription;

    Future<void> listen() async {
      roughness = 0;
      peak = 0;
      subscription = recorded.player.stream.pcm.listen((frame) {
        final samples = frame.samples, channels = frame.channels;
        double at(int i) => samples[i * channels];
        for (var i = 3; i < frame.samplesPerChannel; i++) {
          final difference = at(i) - 3 * at(i - 1) + 3 * at(i - 2) - at(i - 3);
          roughness = max(roughness, difference.abs());
          peak = max(peak, at(i).abs());
        }
      });
    }

    Future<void> change(EqualizerSettings? settings) async {
      await recorded.engine.setEqualizer(settings);
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }

    tearDown(() => subscription.cancel());

    test('changes are smooth and bypassing leaves the original', () async {
      await listen();
      await recorded.play(tones, sampleRate: 48000);
      await Future<void>.delayed(const Duration(milliseconds: 400));
      final original = peak;

      await change((preamp: -10, bands: standardBandsWith(_extreme)));
      await change((preamp: 0, bands: standardBandsWith(List.filled(10, 0))));
      await change((preamp: -6, bands: shaped));
      expect(peak, lessThan(original * 2.2), reason: 'no thump');
      await change(null);
      expect(decibels(roughness), lessThan(-45));

      // What is left of the preamp fades below the audible frequencies.
      await Future<void>.delayed(const Duration(milliseconds: 700));
      peak = 0;
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(peak, closeTo(original, .002));
    });
  });
}

const _impulse = .1;
const _extreme = <double>[8, 6, 4, 2, -4, -6, 0, 3, 6, 8];

/// Long enough for the slowest filter to settle.
List<double> _impulseAt(int sampleRate) => [
  for (var i = 0; i < sampleRate * 2; i++) i == sampleRate ~/ 4 ? _impulse : 0,
];
