import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' show Brightness;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/audio/system_controls.dart';
import '../core/music/music_models.dart';
import '../features/playback/application/playback_session_controller.dart';
import '../shared/localization.dart';
import '../shared/resolved_cover.dart';
import 'app_localizations_provider.dart';
import 'artwork_provider.dart';
import 'audio_engine_provider.dart';
import 'error_reporting.dart';

const _artworkSize = 512;

/// Keeps the system's media controls showing the current track.
///
/// They appear with the first track that opens in this run, because showing
/// them earlier would start the audio engine before it is needed.
final nowPlayingProvider = Provider<void>((ref) {
  final publisher = _NowPlayingPublisher(ref);
  void publish(Object? _, Object? _) => unawaited(publisher.publish());
  ref
    ..listen(
      playbackProvider.select((s) => (s.opened != null, s.current, s.hasNext)),
      publish,
    )
    ..listen(albumCoversProvider, publish)
    ..listen(appLocalizationsProvider, publish)
    ..listen(artworkRevisionProvider, publish);
});

class _NowPlayingPublisher {
  _NowPlayingPublisher(this._ref);

  final Ref _ref;
  int _generation = 0;
  bool _isShown = false;
  ResolvedCover? _cover;
  Uint8List? _artwork;

  Future<void> publish() async {
    final generation = ++_generation;
    bool isCurrent() => _ref.mounted && generation == _generation;
    try {
      // Without an open song, play would start the one the engine last had.
      final playback = _ref.read(playbackProvider);
      final track = playback.opened == null ? null : playback.current;
      if (track == null) {
        _artwork = null;
        _cover = null;
        if (_isShown) await _show(null);
        return;
      }
      final cover = ResolvedCover.of(
        _ref.read,
        track: track,
        physicalSize: _artworkSize.toDouble(),
        // Android writes in white over the cover, whatever the theme.
        brightness: Brightness.dark,
      );
      // Protects background playback at once; later tracks wait for the cover
      // so that a title is never shown with the cover of another track.
      if (!_isShown) await _show(track);
      if (cover != _cover) {
        final artwork = await _draw(cover);
        if (!isCurrent()) return;
        _artwork = artwork;
        _cover = cover;
      }
      if (isCurrent()) await _show(track);
    } catch (error, stack) {
      reportError(error, stack, 'while updating the system media controls');
    }
  }

  Future<void> _show(Track? track) async {
    final engine = _ref.read(audioEngineProvider);
    if (engine is! AudioEngineSystemControls) return;
    _isShown = track != null;
    await (engine as AudioEngineSystemControls).showNowPlaying(
      track == null
          ? null
          : NowPlaying(
              title: track.title,
              artist: _ref
                  .read(appLocalizationsProvider)
                  .artistLabel(track.artist),
              album: track.album,
              hasNext: _ref.read(playbackProvider).hasNext,
              artwork: _artwork,
            ),
    );
  }

  Future<Uint8List?> _draw(ResolvedCover cover) async {
    try {
      return await cover.toPng(_artworkSize);
    } catch (error, stack) {
      reportError(error, stack, 'while drawing the cover of the current track');
      return null;
    }
  }
}
