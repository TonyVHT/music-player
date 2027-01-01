import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_page.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../application/library_controller.dart';
import '../application/library_scan_controller.dart';

class ImportScreen extends ConsumerWidget {
  const ImportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canScan = ref.watch(
      musicSourceProvider.select((source) => source != null),
    );
    return SessionPage(
      title: context.l10n.importMusic,
      child: canScan ? const _ScanView() : const _UnavailableView(),
    );
  }
}

class _UnavailableView extends StatelessWidget {
  const _UnavailableView();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    return EmptyStatePage(
      title: ios ? l.importIos : l.scanLocalLibrary,
      body: l.libraryIntegrationPending,
      icon: Icons.library_add_outlined,
      action: OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(l.goBack),
      ),
    );
  }
}

class _ScanView extends ConsumerWidget {
  const _ScanView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scan = ref.watch(libraryScanProvider);
    final controller = ref.read(libraryScanProvider.notifier);
    final trackCount = ref.watch(
      libraryProvider.select((library) => library.tracks.length),
    );
    Widget startButton(String label) => FilledButton(
      key: const ValueKey('start-scan'),
      onPressed: controller.start,
      child: Text(label),
    );
    final settingsButton = FilledButton(
      key: const ValueKey('open-access-settings'),
      onPressed: controller.openAccessSettings,
      child: Text(l.openSystemSettings),
    );

    return switch (scan.status) {
      LibraryScanStatus.idle => EmptyStatePage(
        title: l.scanLocalLibrary,
        body: l.scanExplanation,
        icon: Icons.library_add_outlined,
        action: startButton(l.startScan),
      ),
      LibraryScanStatus.scanning => EmptyStatePage(
        title: l.scanning,
        body: l.scanProgress(scan.foundCount),
        icon: Icons.manage_search_rounded,
        action: Column(
          children: [
            const SizedBox(width: 160, child: LinearProgressIndicator()),
            const SizedBox(height: 24),
            OutlinedButton(
              key: const ValueKey('cancel-scan'),
              onPressed: controller.cancel,
              child: Text(l.cancel),
            ),
          ],
        ),
      ),
      LibraryScanStatus.finished when trackCount == 0 => EmptyStatePage(
        title: l.scanFoundNothing,
        body: [
          if (scan.summary case final summary? when summary.skipped > 0)
            '${l.scanSkipped(summary.skipped)}.',
          l.scanFoundNothingBody,
        ].join(' '),
        icon: Icons.music_off_outlined,
        action: startButton(l.scanAgain),
      ),
      LibraryScanStatus.finished => EmptyStatePage(
        title: l.libraryUpdated,
        body: [
          l.songCount(trackCount),
          if (scan.summary case final summary?) ...[
            if (summary.added > 0) l.scanAdded(summary.added),
            if (summary.removed > 0) l.scanRemoved(summary.removed),
            if (summary.skipped > 0) l.scanSkipped(summary.skipped),
          ],
        ].join(' · '),
        icon: Icons.library_music_outlined,
        action: _ActionPair(
          primary: FilledButton(
            key: const ValueKey('finish-scan'),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.done),
          ),
          secondary: OutlinedButton(
            key: const ValueKey('start-scan'),
            onPressed: controller.start,
            child: Text(l.scanAgain),
          ),
        ),
      ),
      LibraryScanStatus.accessDenied => EmptyStatePage(
        title: l.musicAccessNeeded,
        body: l.musicAccessNeededBody,
        icon: Icons.lock_outline_rounded,
        action: _ActionPair(
          primary: startButton(l.allowAccess),
          secondary: OutlinedButton(
            key: const ValueKey('open-access-settings'),
            onPressed: controller.openAccessSettings,
            child: Text(l.openSystemSettings),
          ),
        ),
      ),
      LibraryScanStatus.accessBlocked => EmptyStatePage(
        title: l.musicAccessNeeded,
        body: l.musicAccessBlockedBody,
        icon: Icons.lock_outline_rounded,
        action: settingsButton,
      ),
      LibraryScanStatus.failed => EmptyStatePage(
        title: l.scanFailed,
        body: l.scanFailedBody,
        icon: Icons.sync_problem_rounded,
        action: startButton(l.retry),
      ),
    };
  }
}

class _ActionPair extends StatelessWidget {
  const _ActionPair({required this.primary, required this.secondary});
  final Widget primary, secondary;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 12,
    runSpacing: 12,
    children: [primary, secondary],
  );
}
