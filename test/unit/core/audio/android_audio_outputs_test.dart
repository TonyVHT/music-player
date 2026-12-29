import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/audio/android_audio_outputs.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const name = 'com.tonyvht.musixflow/audio_outputs';

  test('reports disconnections and releases its listener', () async {
    final calls = <String>[];
    messenger.setMockMethodCallHandler(const MethodChannel(name), (call) async {
      calls.add(call.method);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(const MethodChannel(name), null),
    );
    var disconnections = 0;
    final subscription = const AndroidAudioOutputs()
        .watchDisconnections()
        .listen((_) => disconnections++);

    await messenger.handlePlatformMessage(
      name,
      const StandardMethodCodec().encodeSuccessEnvelope(null),
      null,
    );
    expect(disconnections, 1);
    await subscription.cancel();
    expect(calls, ['listen', 'cancel']);
  });
}
