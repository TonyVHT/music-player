import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/storage/storage_availability.dart';

/// Platform events are supplied by bootstrap; tests can inject a controlled stream.
final storageEventsProvider = Provider<Stream<StorageVolumeStatus>>(
  (ref) => const Stream.empty(),
);
final storageAvailabilityProvider =
    NotifierProvider<StorageAvailabilityController, StorageAvailability>(
      StorageAvailabilityController.new,
    );

class StorageAvailabilityController extends Notifier<StorageAvailability> {
  @override
  StorageAvailability build() {
    final events = ref.watch(storageEventsProvider);
    final subscription = events.listen(
      (volume) {
        if (ref.mounted) state = state.withVolume(volume);
      },
      onError: (Object error, StackTrace stack) {
        if (ref.mounted) state = state.failed();
        if (error is! StorageMonitoringFailure) _report(error, stack);
      },
    );
    ref.onDispose(() => unawaited(subscription.cancel().catchError(_report)));
    return const StorageAvailability();
  }

  void _report(Object error, StackTrace stack) => FlutterError.reportError(
    FlutterErrorDetails(
      exception: error,
      stack: stack,
      library: 'MusicXFlow',
      context: ErrorDescription('while observing storage availability'),
    ),
  );
}
