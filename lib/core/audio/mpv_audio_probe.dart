import 'dart:async';

import 'package:mpv_audio_kit/mpv_audio_kit.dart' as mpv;

import 'audio_engine_failure.dart';
import 'audio_probe.dart';
import 'mpv_local_files.dart';

/// Opens files paused in a player of its own, which has no output device or
/// media session and so leaves the music that is playing alone.
final class MpvAudioProbe implements AudioProbe {
  MpvAudioProbe(
    this._createPlayer, {
    this.timeout = const Duration(seconds: 5),
  });

  final mpv.PlayerApi Function() _createPlayer;

  /// How long the engine can take to start, which is a failure, or to read a
  /// file, which then counts as unreadable.
  final Duration timeout;
  mpv.PlayerApi? _player;

  @override
  Future<AudioFormat?> probe(Uri source) async {
    try {
      final player = _player ?? await _start();
      return await _read(player, source).timeout(timeout);
    } on mpv.SourceException {
      return null;
    } on mpv.PlayerException catch (_, stackTrace) {
      Error.throwWithStackTrace(AudioEngineFailure.operationFailed, stackTrace);
    } on TimeoutException {
      // Its late events would be taken for those of the next file. The scan
      // does not wait, since a blocked player may never finish closing.
      dispose().ignore();
      return null;
    }
  }

  Future<mpv.PlayerApi> _start() async {
    final player = _createPlayer();
    try {
      await _configure(player).timeout(
        timeout,
        onTimeout: () => throw AudioEngineFailure.operationFailed,
      );
    } catch (_) {
      player.dispose().ignore();
      rethrow;
    }
    return _player = player;
  }

  static Future<void> _configure(mpv.PlayerApi player) async {
    await restrictToLocalFiles(player);
    await player.setAudioDriver('null');
  }

  /// Asks the engine for its state instead of following the streams, which can
  /// omit the moment without audio parameters between two files.
  static Future<AudioFormat?> _read(mpv.PlayerApi player, Uri source) async {
    await player.stop();
    // The engine calls itself idle before it has closed the previous file.
    while (await player.getRawProperty('file-format') != null) {
      await _nextCheck();
    }
    var hasFailed = false;
    final failures = player.stream.error.listen((error) {
      if (error is mpv.EndFileError) hasFailed = true;
    });
    try {
      await player.open(mpv.Media(source.toString()), play: false);
      while (!hasFailed) {
        // Damaged audio is skipped up to the end of the file without an error.
        final hasEnded = await player.getRawProperty('eof-reached') == 'yes';
        // Known once the first samples are decoded.
        if (await player.getRawProperty('audio-params/samplerate') != null) {
          final codec = await player.getRawProperty('audio-codec-name');
          final container = await player.getRawProperty('file-format');
          if (codec == null || container == null) return null;
          return AudioFormat(codec: codec, container: container);
        }
        if (hasEnded) return null;
        await _nextCheck();
      }
      return null;
    } finally {
      unawaited(failures.cancel());
    }
  }

  static Future<void> _nextCheck() =>
      Future<void>.delayed(const Duration(milliseconds: 1));

  @override
  Future<void> dispose() async {
    final player = _player;
    _player = null;
    await player?.dispose();
  }
}
