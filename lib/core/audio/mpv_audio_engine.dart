import 'package:mpv_audio_kit/mpv_audio_kit.dart' as mpv;

import 'audio_engine.dart';
import 'audio_engine_failure.dart';
import 'system_controls.dart';

final class MpvAudioEngine
    implements
        AudioEngine,
        AudioEngineCompletionEvents,
        AudioEngineSystemControls {
  /// Takes ownership of [player] and releases it through [dispose].
  MpvAudioEngine(mpv.PlayerApi player) : _player = player;

  final mpv.PlayerApi _player;

  @override
  Stream<bool> get playWhenReady => _player.stream.playWhenReady;

  @override
  Stream<Duration> get position => _player.stream.position;

  @override
  Stream<Duration> get duration => _player.stream.duration;

  @override
  Stream<void> get completed =>
      _player.stream.completed.distinct().where((value) => value).map((_) {});

  @override
  Stream<AudioEngineFailure> get failures =>
      _player.stream.error.expand<AudioEngineFailure>(
        (error) => switch (error) {
          mpv.EndFileError(isFormatError: true) => const [
            AudioEngineFailure.unsupportedFormat,
          ],
          mpv.EndFileError(isLoadingError: true) => const [
            AudioEngineFailure.sourceUnavailable,
          ],
          mpv.EndFileError(isAudioOutputError: true) => const [
            AudioEngineFailure.outputUnavailable,
          ],
          mpv.EndFileError() => const [AudioEngineFailure.operationFailed],
          mpv.NetworkError(givenUp: true) => const [
            AudioEngineFailure.sourceUnavailable,
          ],
          mpv.LogError(
            prefix: 'mpv_audio_kit',
            level: mpv.LogLevel.error || mpv.LogLevel.fatal,
          ) =>
            const [AudioEngineFailure.outputUnavailable],
          mpv.NetworkError() || mpv.LogError() => const [],
        },
      );

  @override
  Future<void> open(Uri source) async {
    if (source.scheme != 'file' && source.scheme != 'content') {
      throw AudioEngineFailure.unsupportedSource;
    }

    await _execute(
      () => _player.open(mpv.Media(source.toString()), play: false),
    );
  }

  @override
  Future<void> play() => _execute(_player.play);

  @override
  Future<void> pause() => _execute(_player.pause);

  @override
  Future<void> seek(Duration position) =>
      _execute(() => _player.seek(position));

  @override
  Stream<SystemCommand> get systemCommands =>
      _player.stream.mediaSessionCommands.expand(
        (command) => switch (command) {
          mpv.MediaSessionCommandPlay() => const [SystemCommand.play],
          mpv.MediaSessionCommandPause() => const [SystemCommand.pause],
          mpv.MediaSessionCommandPlayPause() => const [
            SystemCommand.togglePlay,
          ],
          mpv.MediaSessionCommandNext() => const [SystemCommand.next],
          mpv.MediaSessionCommandPrevious() => const [SystemCommand.previous],
          _ => const [],
        },
      );

  @override
  Future<void> showNowPlaying(NowPlaying? nowPlaying) => _execute(
    () => _player.setMediaSession(
      nowPlaying == null ? null : _mediaSession(nowPlaying),
    ),
  );

  static mpv.MediaSession _mediaSession(NowPlaying nowPlaying) =>
      mpv.MediaSession(
        title: nowPlaying.title,
        artist: nowPlaying.artist,
        album: nowPlaying.album,
        artwork: switch (nowPlaying.artwork) {
          final bytes? => mpv.MediaSessionArtwork.custom(
            mpv.CoverArt(bytes: bytes, mimeType: 'image/png'),
          ),
          null => mpv.MediaSessionArtwork.embedded,
        },
        actions: {
          mpv.MediaAction.play,
          mpv.MediaAction.pause,
          mpv.MediaAction.playPause,
          mpv.MediaAction.previous,
          if (nowPlaying.hasNext) mpv.MediaAction.next,
          mpv.MediaAction.seek,
        },
        // The app owns the queue (BR-17).
        autoApplyPlaylistNavigation: false,
      );

  @override
  Future<void> dispose() => _execute(_player.dispose);

  Future<void> _execute(Future<void> Function() operation) async {
    try {
      await operation();
    } on mpv.PlayerException catch (error, stackTrace) {
      final failure = switch (error) {
        mpv.PlayerInitException() => AudioEngineFailure.initializationFailed,
        mpv.SourceException() => AudioEngineFailure.sourceUnavailable,
        mpv.PlayerDisposedException() => AudioEngineFailure.disposed,
        mpv.MpvCommandException() ||
        mpv.MediaSessionException() => AudioEngineFailure.operationFailed,
      };

      Error.throwWithStackTrace(failure, stackTrace);
    }
  }
}
