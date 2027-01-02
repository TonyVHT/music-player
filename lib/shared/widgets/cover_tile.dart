import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../localization.dart';

/// A cover with one line of title and another of details below it, so that the
/// tiles of a grid have the same height.
class CoverTile extends StatelessWidget {
  const CoverTile({
    super.key,
    required this.cover,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.onMore,
    this.isCentered = false,
  });
  final Widget Function(double size) cover;
  final String title, subtitle;
  final VoidCallback onTap;

  /// Also opens when the tile is held.
  final VoidCallback? onMore;
  final bool isCentered;

  static const _target = 48.0, _iconSize = 24.0;

  static TextStyle _titleStyle(BuildContext context) =>
      Theme.of(context).textTheme.titleSmall!;
  static TextStyle _subtitleStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall!;

  static double _lineHeight(BuildContext context, TextStyle style) =>
      (MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!)
          .ceilToDouble();

  /// Gives the button its whole height below the title.
  static double _bottom(BuildContext context) =>
      math.max(0, _target - _lineHeight(context, _subtitleStyle(context)));

  static double heightFor(BuildContext context, double width) =>
      width +
      8 +
      _lineHeight(context, _titleStyle(context)) +
      _lineHeight(context, _subtitleStyle(context)) +
      _bottom(context);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final detailsHeight = _lineHeight(context, _subtitleStyle(context));
    final align = isCentered ? TextAlign.center : TextAlign.start;
    Widget line(String text, TextStyle style) => SizedBox(
      height: _lineHeight(context, style),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: align,
        style: style,
      ),
    );
    return Stack(
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: LayoutBuilder(
            builder: (context, constraints) => cover(constraints.maxWidth),
          ),
        ),
        // Above the cover, which would hide the response to a touch.
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            onLongPress: onMore,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AspectRatio(aspectRatio: 1),
                const SizedBox(height: 8),
                line(title, _titleStyle(context)),
                Padding(
                  padding: EdgeInsets.only(
                    right: onMore == null ? 0 : _target,
                    bottom: _bottom(context),
                  ),
                  child: line(
                    subtitle,
                    _subtitleStyle(context)
                        .copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (onMore != null)
          Positioned(
            right: 0,
            bottom: 0,
            child: IconButton(
              tooltip: context.l10n.more,
              color: colors.onSurfaceVariant,
              constraints: const BoxConstraints.tightFor(
                width: _target,
                height: _target,
              ),
              padding: EdgeInsets.zero,
              // Level with the details, which are above the button's center.
              alignment: Alignment(
                1,
                math.min(0, (detailsHeight - _target) / _iconSize),
              ),
              onPressed: onMore,
              icon: const Icon(Icons.more_horiz_rounded, size: _iconSize),
            ),
          ),
      ],
    );
  }
}

/// Columns for covers, fewer with larger text.
int coverColumns(BuildContext context, double width) {
  final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
  return ((width + 16) / (140 * scale + 16)).floor().clamp(1, 5);
}

/// Lays out [CoverTile]s.
class SliverCoverGrid extends StatelessWidget {
  const SliverCoverGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
  });
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.crossAxisExtent;
      final columns = coverColumns(context, width);
      return SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 16,
          mainAxisExtent: CoverTile.heightFor(
            context,
            (width - 16 * (columns - 1)) / columns,
          ),
        ),
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      );
    },
  );
}
