import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/artwork/android_artwork_source.dart';
import 'package:musixflow/core/artwork/artwork_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.tonyvht.musixflow/artwork');
  const artwork = AndroidArtworkSource();
  final track = Uri.parse('content://media/external_primary/audio/media/7');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  void reply(Object? Function(MethodCall call) handler) => messenger
      .setMockMethodCallHandler(channel, (call) async => handler(call));

  test('a cover is requested by address and size', () async {
    late MethodCall request;
    reply((call) {
      request = call;
      return {'size': 2, 'pixels': Uint8List(16)};
    });

    final cover = await artwork.load(track, size: 160);

    expect(request.method, 'load');
    expect(request.arguments, {'uri': '$track', 'size': 160});
    expect(cover!.size, 2);
    expect(cover.bytes, hasLength(16));
  });

  test('a track without a cover is not a failure', () async {
    reply((_) => null);
    expect(await artwork.load(track, size: 160), isNull);
  });

  test('files outside the music library are never requested', () async {
    reply((_) => fail('requested'));
    expect(await artwork.load(Uri.file('/song.flac'), size: 160), isNull);
  });

  for (final (name, Object? Function(MethodCall) handler) in [
    ('an unreadable file', (_) => throw PlatformException(code: 'unavailable')),
    ('a truncated image', (_) => {'size': 2, 'pixels': Uint8List(15)}),
    ('an empty image', (_) => {'size': 0, 'pixels': Uint8List(0)}),
    ('an unknown reply', (_) => {'size': '2'}),
  ]) {
    test('$name is unavailable', () async {
      reply(handler);
      await expectLater(
        artwork.load(track, size: 160),
        throwsA(isA<ArtworkUnavailable>()),
      );
    });
  }

  test('a platform without the channel is unavailable', () async {
    await expectLater(
      artwork.load(track, size: 160),
      throwsA(isA<ArtworkUnavailable>()),
    );
  });
}
