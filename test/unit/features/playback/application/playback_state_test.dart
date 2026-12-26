import 'package:flutter_test/flutter_test.dart';
import 'package:musixflow/core/audio/audio_engine_failure.dart';
import 'package:musixflow/features/playback/application/playback_state.dart';

void main() {
  const cases = <({String name, PlaybackState state, double? progress})>[
    (name: 'unknown duration', state: PlaybackState(), progress: null),
    (
      name: 'invalid negative duration',
      state: PlaybackState(duration: Duration(microseconds: -1)),
      progress: null,
    ),
    (
      name: 'an opening source',
      state: PlaybackState(isOpening: true, duration: Duration(minutes: 2)),
      progress: null,
    ),
    (
      name: 'sub-millisecond duration',
      state: PlaybackState(
        position: Duration(microseconds: 125),
        duration: Duration(microseconds: 500),
      ),
      progress: 0.25,
    ),
    (
      name: 'negative position',
      state: PlaybackState(
        position: Duration(seconds: -1),
        duration: Duration(minutes: 2),
      ),
      progress: 0,
    ),
    (
      name: 'a position past the end',
      state: PlaybackState(
        position: Duration(minutes: 3),
        duration: Duration(minutes: 2),
      ),
      progress: 1,
    ),
    (
      name: 'a known position and duration',
      state: PlaybackState(
        position: Duration(minutes: 1),
        duration: Duration(minutes: 2),
      ),
      progress: 0.5,
    ),
  ];

  for (final scenario in cases) {
    test('calculates progress for ${scenario.name}', () {
      expect(scenario.state.progress, scenario.progress);
    });
  }

  test('updates selected fields without mutating the previous state', () {
    final source = Uri.file('/music/track.flac');
    final original = PlaybackState(
      source: source,
      playWhenReady: true,
      duration: const Duration(minutes: 3),
      failure: AudioEngineFailure.operationFailed,
    );

    final updated = original.copyWith(position: const Duration(seconds: 15));

    expect(original.position, Duration.zero);
    expect(updated.position, const Duration(seconds: 15));
    expect(updated.source, source);
    expect(updated.playWhenReady, isTrue);
    expect(updated.duration, original.duration);
    expect(updated.failure, original.failure);
  });

  test('can clear nullable values without changing other fields', () {
    final original = PlaybackState(
      source: Uri.file('/music/track.flac'),
      position: const Duration(seconds: 15),
      failure: AudioEngineFailure.sourceUnavailable,
    );

    final cleared = original.copyWith(source: () => null, failure: () => null);

    expect(cleared.source, isNull);
    expect(cleared.failure, isNull);
    expect(cleared.position, original.position);
    expect(original.source, isNotNull);
    expect(original.failure, AudioEngineFailure.sourceUnavailable);
  });

  test('equal snapshots share equality and hash codes', () {
    final snapshot = PlaybackState(
      source: Uri.file('/music/track.flac'),
      position: const Duration(seconds: 15),
    );
    final equivalent = snapshot.copyWith();

    expect(equivalent, snapshot);
    expect(equivalent.hashCode, snapshot.hashCode);
    expect(snapshot.copyWith(isOpening: true), isNot(snapshot));
    expect(snapshot.copyWith(playWhenReady: true), isNot(snapshot));
    expect(
      snapshot.copyWith(duration: const Duration(minutes: 3)),
      isNot(snapshot),
    );
    expect(
      snapshot.copyWith(failure: () => AudioEngineFailure.operationFailed),
      isNot(snapshot),
    );
    expect(snapshot.copyWith(source: () => null), isNot(snapshot));
  });
}
