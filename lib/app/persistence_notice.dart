import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../shared/localization.dart';
import '../shared/widgets/notice_card.dart';
import 'persistence.dart';

/// Stays visible while the Listener's changes are not being stored.
class PersistenceNotice extends ConsumerWidget {
  const PersistenceNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final message = switch (ref.watch(persistenceProvider)) {
      PersistenceStatus.loadFailed => l.storageLoadFailed,
      PersistenceStatus.saveFailed => l.storageSaveFailed,
      PersistenceStatus.loading || PersistenceStatus.ready => null,
    };
    return message == null
        ? const SizedBox.shrink()
        : NoticeCard(message: message);
  }
}
