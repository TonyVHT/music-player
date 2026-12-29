import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../localization.dart';

class ReorderableReadingList extends StatelessWidget {
  const ReorderableReadingList({
    super.key,
    required this.header,
    required this.itemCount,
    required this.itemBuilder,
    required this.onMove,
  });
  final List<Widget> header;
  final int itemCount;

  /// Every built item needs a key that stays stable across moves.
  final IndexedWidgetBuilder itemBuilder;
  final void Function(int from, int to) onMove;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: ReorderableListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        buildDefaultDragHandles: false,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: header,
        ),
        onReorderItem: (from, to) {
          if (to != from) onMove(from, to);
        },
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      ),
    ),
  );
}

class TrackDragHandle extends StatelessWidget {
  const TrackDragHandle({
    super.key,
    required this.index,
    required this.title,
    this.onMoveUp,
    this.onMoveDown,
  });
  final int index;
  final String title;
  final VoidCallback? onMoveUp, onMoveDown;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.reorderItem(title),
    customSemanticsActions: {
      CustomSemanticsAction(label: context.l10n.moveUp): ?onMoveUp,
      CustomSemanticsAction(label: context.l10n.moveDown): ?onMoveDown,
    },
    child: Tooltip(
      message: context.l10n.reorderItem(title),
      child: ReorderableDragStartListener(
        index: index,
        child: const SizedBox(
          width: 48,
          height: 48,
          child: Icon(Icons.drag_handle_rounded),
        ),
      ),
    ),
  );
}
