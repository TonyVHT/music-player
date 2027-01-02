import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart' as mpv;

import '../core/audio/audio_engine.dart';
import '../core/audio/audio_engine_failure.dart';
import '../core/audio/audio_probe.dart';
import '../core/audio/equalizer_settings.dart';
import '../core/audio/mpv_audio_engine.dart';
import '../core/audio/mpv_audio_probe.dart';
import '../features/equalizer/application/equalizer_controller.dart';
import 'error_reporting.dart';

/// Each factory call transfers a fresh engine to its owning provider.
final audioEngineFactoryProvider = Provider<AudioEngine Function()>(
  (ref) => _createAudioEngine,
);

final audioEngineProvider = Provider<AudioEngine>((ref) {
  final createEngine = ref.watch(audioEngineFactoryProvider);
  final engine = createEngine();

  // Set before the first source opens, so that it already starts equalized.
  if (engine case final AudioEngineEqualizer equalizer) {
    ref.listen(equalizerSettingsProvider, (_, settings) {
      unawaited(_setEqualizer(equalizer, settings));
    }, fireImmediately: true);
  }
  ref.onDispose(() {
    unawaited(_disposeAudioEngine(engine));
  });

  return engine;
});

/// Each call transfers a fresh probe, which the caller disposes.
final audioProbeFactoryProvider = Provider<AudioProbe Function()>(
  (ref) => _createAudioProbe,
);

/// The rate at which the equalizer processes the open file; without a value
/// until a file has opened.
final equalizerRateProvider = StreamProvider<int>(
  (ref) => switch (ref.watch(audioEngineProvider)) {
    final AudioEngineEqualizer equalizer => equalizer.equalizerRate,
    _ => const Stream.empty(),
  },
);

/// Disconnected headphones, supplied by bootstrap.
final audioDisconnectionsProvider = Provider<Stream<void>>(
  (ref) => const Stream.empty(),
);

AudioEngine _createAudioEngine() {
  mpv.MpvAudioKit.ensureInitialized();
  return MpvAudioEngine(
    mpv.Player(configuration: MpvAudioEngine.configuration),
  );
}

AudioProbe _createAudioProbe() {
  mpv.MpvAudioKit.ensureInitialized();
  return MpvAudioProbe(
    () => mpv.Player(
      // Unreadable files are expected, and a probe has no place to resume.
      configuration: const mpv.PlayerConfiguration(
        logLevel: mpv.LogLevel.off,
        resumePlayback: false,
      ),
    ),
  );
}

Future<void> _setEqualizer(
  AudioEngineEqualizer equalizer,
  EqualizerSettings? settings,
) async {
  try {
    await equalizer.setEqualizer(settings);
  } on AudioEngineFailure catch (failure, stackTrace) {
    if (failure == AudioEngineFailure.disposed) return;
    reportError(failure, stackTrace, 'while changing the equalizer');
  }
}

Future<void> _disposeAudioEngine(AudioEngine engine) async {
  try {
    await engine.dispose();
  } catch (error, stackTrace) {
    reportError(error, stackTrace, 'while disposing the audio engine');
  }
}
