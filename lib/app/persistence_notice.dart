import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../shared/localization.dart';
import '../shared/widgets/common.dart';
import '../shared/widgets/notice_card.dart';
import 'persistence.dart';

/// Stays visible while the Listener's changes are not being stored.
class PersistenceNotice extends ConsumerWidget {
  const PersistenceNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final status = ref.watch(persistenceProvider);
    final message = _storageProblem(l, status);
    return message == null
        ? const SizedBox.shrink()
        : NoticeCard(
            message: message,
            action: status == PersistenceStatus.saveFailed
                ? TextButton(
                    onPressed: ref.read(persistenceProvider.notifier).retry,
                    child: Text(l.retry),
                  )
                : null,
          );
  }
}

String? _storageProblem(AppLocalizations l, PersistenceStatus status) =>
    switch (status) {
      PersistenceStatus.loadFailed => l.storageLoadFailed,
      PersistenceStatus.saveFailed => l.storageSaveFailed,
      PersistenceStatus.loading || PersistenceStatus.ready => null,
    };

/// Says that a change was made, unless changes are not being stored.
void noticeComplete(BuildContext context, WidgetRef ref) {
  final l = context.l10n;
  final problem = _storageProblem(l, ref.read(persistenceProvider));
  notice(context, problem ?? l.operationComplete);
}
