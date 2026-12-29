import 'package:flutter/services.dart';

import 'artwork_source.dart';

/// Reads covers through the channel in `ArtworkReader.kt`.
class AndroidArtworkSource implements ArtworkSource {
  const AndroidArtworkSource();

  static const _channel = MethodChannel('com.tonyvht.musixflow/artwork');

  @override
  Future<ArtworkPixels?> load(Uri track, {required int size}) async {
    // Only the system's music library has content addresses.
    if (track.scheme != 'content') return null;
    try {
      final cover = await _channel.invokeMapMethod<String, Object?>('load', {
        'uri': track.toString(),
        'size': size,
      });
      return switch (cover) {
        null => null,
        {'size': final int side, 'pixels': final Uint8List pixels}
            when side > 0 && pixels.length == side * side * 4 =>
          ArtworkPixels(side, pixels),
        _ => throw const ArtworkUnavailable(),
      };
    } on PlatformException catch (_, stack) {
      Error.throwWithStackTrace(const ArtworkUnavailable(), stack);
    } on MissingPluginException catch (_, stack) {
      Error.throwWithStackTrace(const ArtworkUnavailable(), stack);
    }
  }
}
