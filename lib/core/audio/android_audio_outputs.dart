import 'package:flutter/services.dart';

class AndroidAudioOutputs {
  const AndroidAudioOutputs();
  static const _channel = EventChannel('com.tonyvht.musixflow/audio_outputs');

  /// Emits when headphones or another external output are disconnected.
  Stream<void> watchDisconnections() => _channel.receiveBroadcastStream();
}
