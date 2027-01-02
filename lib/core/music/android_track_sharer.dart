import 'package:flutter/services.dart';

import 'track_sharer.dart';

/// Opens the system's share sheet through the channel in `TrackSharer.kt`.
class AndroidTrackSharer implements TrackSharer {
  const AndroidTrackSharer();

  static const _channel = MethodChannel('com.tonyvht.musixflow/track_sharer');

  @override
  Future<void> share(Uri source) async {
    try {
      await _channel.invokeMethod<void>('share', {'uri': '$source'});
    } on PlatformException catch (_, stack) {
      Error.throwWithStackTrace(const TrackShareFailure(), stack);
    } on MissingPluginException catch (_, stack) {
      Error.throwWithStackTrace(const TrackShareFailure(), stack);
    }
  }
}
