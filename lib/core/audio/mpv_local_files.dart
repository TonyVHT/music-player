import 'package:mpv_audio_kit/mpv_audio_kit.dart' as mpv;

/// Keeps [player] from opening anything except the file it is given.
///
/// Playlists, cue sheets, and streaming manifests can be named like songs, and
/// the engine would otherwise open the addresses and files they name (BR-19).
Future<void> restrictToLocalFiles(mpv.PlayerApi player) async {
  await player.setRawProperty('access-references', 'no');
  // A second barrier, in FFmpeg, which makes the requests.
  const filesOnly = 'protocol_whitelist=file';
  await player.setRawProperty('demuxer-lavf-o', filesOnly);
  await player.setRawProperty('stream-lavf-o', filesOnly);
}
