import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/artwork_provider.dart';
import '../../../app/audio_engine_provider.dart';
import '../../../app/error_reporting.dart';
import '../../../app/persistence.dart';
import '../../../app/storage_availability_provider.dart';
import '../../../core/audio/audio_probe.dart';
import '../domain/music_source.dart';
import '../domain/track_scan_repository.dart';
import 'library_controller.dart';
import 'library_scanner.dart';

/// Supplied by bootstrap on platforms whose music can be scanned.
final musicSourceProvider = Provider<MusicSource?>((ref) => null);

final libraryScanProvider =
    NotifierProvider<LibraryScanController, LibraryScanState>(
      LibraryScanController.new,
    );

enum LibraryScanStatus {
  idle,
  scanning,
  finished,
  accessDenied,
  accessBlocked,

  /// The scan did not complete, so the library stays as it was.
  failed,
}

class LibraryScanState {
  const LibraryScanState(this.status, {this.foundCount = 0, this.summary});
  final LibraryScanStatus status;

  /// Files read so far by the running scan.
  final int foundCount;

  /// What the last finished scan changed.
  final TrackScanSummary? summary;

  bool get needsAccess =>
      status == LibraryScanStatus.accessDenied ||
      status == LibraryScanStatus.accessBlocked;
}

/// Owns the scan, which continues when its screen closes.
class LibraryScanController extends Notifier<LibraryScanState> {
  /// Files read at the same time. More did not help on a phone with 8 cores.
  static const probeCount = 4;

  bool _isRunning = false;
  bool _isCanceled = false;

  @override
  LibraryScanState build() => const LibraryScanState(LibraryScanStatus.idle);

  /// Asks for access when needed, then updates the library.
  Future<void> start() async {
    final source = ref.read(musicSourceProvider);
    final repositories = ref.read(repositoriesProvider);
    if (source == null || repositories == null || _isRunning) return;
    _isRunning = true;
    _isCanceled = false;
    final probes = <AudioProbe>[];
    try {
      final access = await source.requestAccess();
      if (!ref.mounted) return;
      _applyAccess(access);
      if (access != MusicAccess.granted) return;
      // Without the stored library, replacing the one in memory would lose it.
      if (ref.read(persistenceProvider) == PersistenceStatus.loadFailed) {
        state = const LibraryScanState(LibraryScanStatus.failed);
        return;
      }
      state = const LibraryScanState(LibraryScanStatus.scanning);
      final createProbe = ref.read(audioProbeFactoryProvider);
      for (var i = 0; i < probeCount; i++) {
        probes.add(createProbe());
      }
      final scanner = LibraryScanner(source, repositories.trackScan, probes);
      final summary = await scanner.scan(
        onProgress: (foundCount) {
          if (!ref.mounted) return;
          state = LibraryScanState(
            LibraryScanStatus.scanning,
            foundCount: foundCount,
          );
        },
        isCanceled: () => _isCanceled || !ref.mounted,
      );
      if (!ref.mounted) return;
      if (summary == null) {
        state = const LibraryScanState(LibraryScanStatus.idle);
        return;
      }
      final tracks = await repositories.library.loadTracks();
      if (!ref.mounted) return;
      ref.read(libraryProvider.notifier).replaceTracks(tracks);
      ref.read(artworkRevisionProvider.notifier).advance();
      state = LibraryScanState(LibraryScanStatus.finished, summary: summary);
    } on MusicSourceFailure catch (failure) {
      if (!ref.mounted) return;
      if (failure == MusicSourceFailure.accessDenied) {
        _applyAccess(MusicAccess.denied);
      } else {
        state = const LibraryScanState(LibraryScanStatus.failed);
      }
    } catch (error, stack) {
      reportError(error, stack, 'while scanning the music library');
      if (ref.mounted) {
        state = const LibraryScanState(LibraryScanStatus.failed);
      }
    } finally {
      _isRunning = false;
      for (final probe in probes) {
        unawaited(_disposeProbe(probe));
      }
    }
  }

  static Future<void> _disposeProbe(AudioProbe probe) async {
    try {
      await probe.dispose();
    } catch (error, stack) {
      reportError(error, stack, 'while releasing the audio probe');
    }
  }

  void cancel() => _isCanceled = true;

  /// Reflects access changed outside the app, such as in system settings.
  /// A scan that was waiting for access continues.
  Future<void> refreshAccess() async {
    final source = ref.read(musicSourceProvider);
    if (source == null || _isRunning) return;
    try {
      final access = await source.checkAccess();
      if (!ref.mounted || _isRunning) return;
      final isGranted = access == MusicAccess.granted;
      ref
          .read(storageAvailabilityProvider.notifier)
          .setMusicAccess(isGranted: isGranted);
      if (isGranted && state.needsAccess) await start();
    } on MusicSourceFailure catch (failure, stack) {
      reportError(failure, stack, 'while checking access to the music');
    }
  }

  Future<void> openAccessSettings() async {
    try {
      await ref.read(musicSourceProvider)?.openAccessSettings();
    } on MusicSourceFailure catch (failure, stack) {
      reportError(failure, stack, 'while opening the access settings');
    }
  }

  void _applyAccess(MusicAccess access) {
    ref
        .read(storageAvailabilityProvider.notifier)
        .setMusicAccess(isGranted: access == MusicAccess.granted);
    if (access == MusicAccess.granted) return;
    state = LibraryScanState(
      access == MusicAccess.blocked
          ? LibraryScanStatus.accessBlocked
          : LibraryScanStatus.accessDenied,
    );
  }
}
