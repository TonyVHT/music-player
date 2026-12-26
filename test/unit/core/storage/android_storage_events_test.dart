import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/storage/android_storage_events.dart';
import 'package:musixflow/core/storage/storage_availability.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const name = 'com.tonyvht.musixflow/storage';
  const channel = MethodChannel(name);
  const codec = StandardMethodCodec();
  late List<String> calls;
  setUp(() {
    calls = [];
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call.method);
      return null;
    });
  });
  tearDown(
    () =>
        binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null),
  );

  test(
    'the Android boundary decodes events and releases its listener',
    () async {
      final received = <StorageVolumeStatus>[];
      final subscription = const AndroidStorageEvents().watch().listen(
        received.add,
      );
      await binding.defaultBinaryMessenger.handlePlatformMessage(
        name,
        codec.encodeSuccessEnvelope({
          'id': 'TEST-SD',
          'available': false,
          'root': 'file:///storage/TEST-SD',
        }),
        null,
      );
      expect(received.single.id, 'TEST-SD');
      expect(received.single.available, isFalse);
      expect(received.single.root, Uri.file('/storage/TEST-SD'));
      await subscription.cancel();
      expect(calls, ['listen', 'cancel']);
    },
  );

  test(
    'malformed events and platform errors become typed monitoring failures',
    () async {
      final errors = <Object>[];
      final subscription = const AndroidStorageEvents().watch().listen(
        (_) {},
        onError: errors.add,
      );
      for (final event in [
        {'id': '', 'available': false},
        {'id': 'card', 'available': false, 'root': 'https://example.test/'},
        {'id': 'card', 'available': 'false'},
      ]) {
        await binding.defaultBinaryMessenger.handlePlatformMessage(
          name,
          codec.encodeSuccessEnvelope(event),
          null,
        );
      }
      await binding.defaultBinaryMessenger.handlePlatformMessage(
        name,
        codec.encodeErrorEnvelope(
          code: 'storage_monitor_unavailable',
          message: 'Unavailable',
        ),
        null,
      );
      expect(errors, [
        StorageMonitoringFailure.invalidEvent,
        StorageMonitoringFailure.invalidEvent,
        StorageMonitoringFailure.invalidEvent,
        StorageMonitoringFailure.unavailable,
      ]);
      await subscription.cancel();
    },
  );
}
