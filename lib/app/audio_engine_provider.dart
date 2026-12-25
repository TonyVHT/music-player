import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart' as mpv;

import '../core/audio/audio_engine.dart';
import '../core/audio/mpv_audio_engine.dart';

/// Each factory call transfers a fresh engine to its owning provider.
final audioEngineFactoryProvider = Provider<AudioEngine Function()>(
  (ref) => _createAudioEngine,
);

final audioEngineProvider = Provider<AudioEngine>((ref) {
  final createEngine = ref.watch(audioEngineFactoryProvider);
  final engine = createEngine();

  ref.onDispose(() {
    unawaited(_disposeAudioEngine(engine));
  });

  return engine;
});

AudioEngine _createAudioEngine() {
  mpv.MpvAudioKit.ensureInitialized();
  return MpvAudioEngine(mpv.Player());
}

Future<void> _disposeAudioEngine(AudioEngine engine) async {
  try {
    await engine.dispose();
  } catch (error, stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'MusicXFlow',
        context: ErrorDescription('while disposing the audio engine'),
      ),
    );
  }
}
