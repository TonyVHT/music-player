import 'package:flutter/services.dart';

import '../domain/cover_images.dart';

/// Opens the system's image picker through the channel in `CoverPicker.kt`.
class AndroidCoverPicker implements CoverPicker {
  const AndroidCoverPicker();

  static const _channel = MethodChannel('com.tonyvht.musixflow/cover_picker');

  @override
  Future<Uint8List?> pick() async {
    try {
      return await _channel.invokeMethod<Uint8List>('pick');
    } on PlatformException catch (_, stack) {
      Error.throwWithStackTrace(const CoverImageFailure(), stack);
    } on MissingPluginException catch (_, stack) {
      Error.throwWithStackTrace(const CoverImageFailure(), stack);
    }
  }
}
