import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;

import '../../../app/audio_engine_provider.dart';
import '../../../core/audio/audio_engine.dart';
import '../../../core/audio/audio_engine_failure.dart';
import 'playback_state.dart';

final playbackControllerProvider =
    NotifierProvider<PlaybackController, PlaybackState>(PlaybackController.new);

final _commandQueueProvider = Provider<_PlaybackCommandQueue>((ref) {
  return _PlaybackCommandQueue(ref.watch(audioEngineProvider));
});

/// Serializes commands; expected engine failures are exposed through state.
/// In-flight native work may finish after disposal, but cannot update state.
final class PlaybackController extends Notifier<PlaybackState> {
  @override
  PlaybackState build() {
    final owner = ref;
    final AudioEngine engine;
    try {
      engine = owner.watch(audioEngineProvider);
    } catch (error) {
      final failure = _expectedFailure(error);
      if (failure == null) rethrow;
      return PlaybackState(failure: failure);
    }

    _listen(
      owner,
      engine.playWhenReady,
      (value) => state.copyWith(playWhenReady: value),
    );
    _listen(owner, engine.position, (value) => state.copyWith(position: value));
    _listen(owner, engine.duration, (value) => state.copyWith(duration: value));
    _listen(
      owner,
      engine.failures,
      (failure) => state.copyWith(failure: () => failure),
    );

    return const PlaybackState();
  }

  Future<void> open(Uri source) => _enqueue((engine, owner) async {
    state = state.copyWith(isOpening: true, failure: () => null);

    try {
      await engine.open(source);
      if (owner.mounted) {
        state = state.copyWith(source: () => source);
      }
    } finally {
      if (owner.mounted) {
        state = state.copyWith(isOpening: false);
      }
    }
  });

  Future<void> play() => _enqueue((engine, _) => engine.play());

  Future<void> pause() => _enqueue((engine, _) => engine.pause());

  Future<void> seek(Duration position) =>
      _enqueue((engine, _) => engine.seek(position));

  Future<void> _enqueue(
    Future<void> Function(AudioEngine engine, Ref owner) command,
  ) async {
    final owner = ref;
    if (!owner.mounted) return;

    try {
      final queue = owner.read(_commandQueueProvider);
      await queue.run(() async {
        if (!owner.mounted) return;
        await command(queue.engine, owner);
      });
    } catch (error) {
      final failure = _expectedFailure(error);
      if (failure == null) rethrow;
      if (owner.mounted) {
        state = state.copyWith(failure: () => failure);
      }
    }
  }

  void _listen<T>(
    Ref owner,
    Stream<T> stream,
    PlaybackState Function(T value) update,
  ) {
    final subscription = stream.listen(
      (value) {
        if (owner.mounted) state = update(value);
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!owner.mounted) return;

        if (error is AudioEngineFailure) {
          state = state.copyWith(failure: () => error);
        } else {
          _reportError(error, stackTrace, 'while listening to audio events');
        }
      },
    );

    owner.onDispose(() {
      unawaited(_cancelSubscription(subscription));
    });
  }
}

/// Kept with the engine so controller recreation cannot overlap native work.
final class _PlaybackCommandQueue {
  _PlaybackCommandQueue(this.engine);

  final AudioEngine engine;
  Future<void> _pending = Future<void>.value();

  Future<void> run(Future<void> Function() command) async {
    final previous = _pending;
    final completed = Completer<void>();
    _pending = completed.future;
    try {
      await previous;
      await command();
    } finally {
      completed.complete();
    }
  }
}

AudioEngineFailure? _expectedFailure(Object error) {
  while (error is ProviderException) {
    error = error.exception;
  }
  return error is AudioEngineFailure ? error : null;
}

Future<void> _cancelSubscription(
  StreamSubscription<Object?> subscription,
) async {
  try {
    await subscription.cancel();
  } catch (error, stackTrace) {
    _reportError(error, stackTrace, 'while canceling playback subscriptions');
  }
}

void _reportError(Object error, StackTrace stackTrace, String context) {
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: error,
      stack: stackTrace,
      library: 'MusicXFlow',
      context: ErrorDescription(context),
    ),
  );
}
