import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/preferences.dart';
import '../../../shared/localization.dart';

class LibraryToolbar extends ConsumerWidget {
  const LibraryToolbar({
    super.key,
    required this.songCount,
    required this.onSort,
  });
  final int songCount;
  final VoidCallback onSort;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final layout = ref.watch(
      preferencesProvider.select((p) => p.libraryLayout),
    );
    return Row(
      children: [
        Expanded(
          child: Text(
            l.songCount(songCount),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        IconButton(
          key: const ValueKey('toggle-library-layout'),
          tooltip: layout == LibraryLayout.list ? l.gridView : l.listView,
          onPressed: () => ref
              .read(preferencesProvider.notifier)
              .setLibraryLayout(
                layout == LibraryLayout.list
                    ? LibraryLayout.grid
                    : LibraryLayout.list,
              ),
          icon: Icon(
            layout == LibraryLayout.list
                ? Icons.grid_view_rounded
                : Icons.view_list_rounded,
          ),
        ),
        IconButton(
          tooltip: l.sort,
          onPressed: onSort,
          icon: const Icon(Icons.sort_rounded),
        ),
      ],
    );
  }
}
