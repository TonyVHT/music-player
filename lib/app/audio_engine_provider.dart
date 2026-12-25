import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart' as mpv;

import '../core/audio/audio_engine.dart';
import '../core/audio/mpv_audio_engine.dart';

final audioEngineProvider = Provider<AudioEngine>((ref) {
  mpv.MpvAudioKit.ensureInitialized();

  final engine = MpvAudioEngine(mpv.Player());

  ref.onDispose(() {
    unawaited(_disposeAudioEngine(engine));
  });

  return engine;
});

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
