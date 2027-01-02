import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/music/android_track_sharer.dart';
import 'package:musixflow/core/music/track_sharer.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const channel = MethodChannel('com.tonyvht.musixflow/track_sharer');
  final song = Uri.parse('content://media/external/audio/media/7');

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('sends the address of the song', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
    await const AndroidTrackSharer().share(song);
    expect(calls.single.method, 'share');
    expect(calls.single.arguments, {'uri': '$song'});
  });

  test('reports a song that cannot be shared', () async {
    final failsToShare = throwsA(isA<TrackShareFailure>());
    await expectLater(const AndroidTrackSharer().share(song), failsToShare);
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'unavailable'),
    );
    await expectLater(const AndroidTrackSharer().share(song), failsToShare);
  });
}
