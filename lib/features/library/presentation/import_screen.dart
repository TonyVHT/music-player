import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/navigation.dart';
import '../../../app/session_page.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../application/library_controller.dart';
import '../application/library_scan_controller.dart';

void openImport(BuildContext context) =>
    openScreen(context, const ImportScreen(), name: importRoute);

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

class _ScanView extends ConsumerStatefulWidget {
  const _ScanView();
  @override
  ConsumerState<_ScanView> createState() => _ScanViewState();
}

class _ScanViewState extends ConsumerState<_ScanView> {
  bool _isClosing = false;

  /// Returns to the library. The app shows the result.
  void _closeWhenUpdated(LibraryScanState? previous, LibraryScanState scan) {
    if (previous?.status != LibraryScanStatus.scanning ||
        scan.status != LibraryScanStatus.finished ||
        ref.read(libraryProvider).tracks.isEmpty) {
      return;
    }
    _isClosing = true;
    final route = ModalRoute.of(context)!;
    final navigator = Navigator.of(context);
    // Another screen, such as the player, can be open on top.
    route.isCurrent ? navigator.pop() : navigator.removeRoute(route);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scan = ref.watch(libraryScanProvider);
    ref.listen(libraryScanProvider, _closeWhenUpdated);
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

    // The progress stays while the screen closes.
    return switch (_isClosing ? LibraryScanStatus.scanning : scan.status) {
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
      LibraryScanStatus.idle || LibraryScanStatus.finished => EmptyStatePage(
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
