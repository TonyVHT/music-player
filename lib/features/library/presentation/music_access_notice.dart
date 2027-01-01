import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/storage_availability_provider.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/notice_card.dart';
import '../application/library_controller.dart';
import '../application/library_scan_controller.dart';
import 'import_screen.dart';

/// Checks access whenever the app becomes visible, and explains why a saved
/// library cannot be played without it.
class MusicAccessNotice extends ConsumerStatefulWidget {
  const MusicAccessNotice({super.key});

  @override
  ConsumerState<MusicAccessNotice> createState() => _MusicAccessNoticeState();
}

class _MusicAccessNoticeState extends ConsumerState<MusicAccessNotice> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshAccess);
    _refreshAccess();
  }

  void _refreshAccess() =>
      unawaited(ref.read(libraryScanProvider.notifier).refreshAccess());

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasAccess = ref.watch(
      storageAvailabilityProvider.select((storage) => storage.hasMusicAccess),
    );
    final hasTracks = ref.watch(
      visibleTracksProvider.select((tracks) => tracks.isNotEmpty),
    );
    if (hasAccess || !hasTracks) return const SizedBox.shrink();
    return NoticeCard(
      message: context.l10n.musicAccessLost,
      action: TextButton(
        key: const ValueKey('restore-music-access'),
        onPressed: () {
          unawaited(ref.read(libraryScanProvider.notifier).start());
          openScreen(context, const ImportScreen());
        },
        child: Text(context.l10n.allowAccess),
      ),
    );
  }
}
