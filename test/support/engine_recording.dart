import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:mpv_audio_kit/mpv_audio_kit.dart' as mpv;
import 'package:musixflow/core/audio/equalizer_settings.dart';
import 'package:musixflow/core/audio/mpv_audio_engine.dart';

/// Runs the bundled engine of the development computer without its speakers.
class RecordedEngine {
  RecordedEngine._(this.player, this._directory)
    : engine = MpvAudioEngine(player);

  final mpv.Player player;
  final MpvAudioEngine engine;
  final Directory _directory;

  /// What a new subscriber to the engine received after [record].
  late final int equalizerRate;

  static Future<RecordedEngine> start() async {
    mpv.MpvAudioKit.ensureInitialized();
    final player = mpv.Player(configuration: MpvAudioEngine.configuration);
    return RecordedEngine._(
      player,
      Directory.systemTemp.createTempSync('musixflow_engine'),
    );
  }

  /// Both channels of what the engine sends to the device, as fast as it can
  /// process [samples], the same in all [channels] of the file, followed by the rate it chose. Disposes the engine.
  Future<(Float32List, int)> record(
    List<double> samples, {
    required int sampleRate,
    EqualizerSettings? settings,
    int channels = 2,
  }) async {
    final output = File('${_directory.path}/output.pcm');
    await player.setAudioDriver('pcm');
    await player.setRawProperty('ao-pcm-file', output.path);
    await player.setRawProperty('ao-pcm-waveheader', 'no');
    await player.setRawProperty('audio-channels', 'stereo');
    await engine.setEqualizer(settings);
    await engine.open(_write(samples, sampleRate, channels));
    final rate = player.stream.audioOutParams.firstWhere(
      (params) => params.sampleRate != null,
    );
    final completed = engine.completed.first;
    await engine.play();
    final outputRate = (await rate).sampleRate!;
    await completed;
    equalizerRate = await engine.equalizerRate.first;
    // Closes the file. Stopping instead would discard the last block when the
    // output has not taken it yet.
    await engine.dispose();
    return (Float32List.sublistView(output.readAsBytesSync()), outputRate);
  }

  /// Plays [samples] in real time and in silence.
  Future<void> play(List<double> samples, {required int sampleRate}) async {
    await player.setAudioDriver('null');
    await engine.open(_write(samples, sampleRate, 2));
    await engine.play();
  }

  Future<void> dispose() async {
    await engine.dispose();
    _directory.deleteSync(recursive: true);
  }

  /// A WAV file of 32-bit floating-point samples.
  Uri _write(List<double> samples, int sampleRate, int channels) {
    final bytesPerFrame = 4 * channels;
    final size = samples.length * bytesPerFrame;
    final bytes = ByteData(44 + size);
    void text(int offset, String value) {
      for (final (index, unit) in value.codeUnits.indexed) {
        bytes.setUint8(offset + index, unit);
      }
    }

    text(0, 'RIFF');
    bytes.setUint32(4, 36 + size, Endian.little);
    text(8, 'WAVEfmt ');
    bytes
      ..setUint32(16, 16, Endian.little)
      ..setUint16(20, 3, Endian.little)
      ..setUint16(22, channels, Endian.little)
      ..setUint32(24, sampleRate, Endian.little)
      ..setUint32(28, sampleRate * bytesPerFrame, Endian.little)
      ..setUint16(32, bytesPerFrame, Endian.little)
      ..setUint16(34, 32, Endian.little);
    text(36, 'data');
    bytes.setUint32(40, size, Endian.little);
    for (final (index, sample) in samples.indexed) {
      final offset = 44 + index * bytesPerFrame;
      for (var channel = 0; channel < channels; channel++) {
        bytes.setFloat32(offset + 4 * channel, sample, Endian.little);
      }
    }
    final file = File('${_directory.path}/input.wav')
      ..writeAsBytesSync(bytes.buffer.asUint8List());
    return file.uri;
  }
}

double decibels(double amplitude) => 20 * log(amplitude) / ln10;
