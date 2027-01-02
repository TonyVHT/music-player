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
    this.isPlaying = false,
  });
  final Widget Function(double size) cover;
  final String title, subtitle;
  final VoidCallback onTap;

  /// Also opens when the tile is held.
  final VoidCallback? onMore;
  final bool isCentered;

  /// Marks the cover and the title of the current song.
  final bool isPlaying;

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
    Widget line(String text, TextStyle style, {String? label}) => SizedBox(
      height: _lineHeight(context, style),
      child: Text(
        text,
        semanticsLabel: label,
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
            builder: (context, constraints) => Stack(
              children: [
                cover(constraints.maxWidth),
                if (isPlaying)
                  const Positioned(left: 8, bottom: 8, child: _PlayingBadge()),
              ],
            ),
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
                line(
                  title,
                  isPlaying
                      ? _titleStyle(context).copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        )
                      : _titleStyle(context),
                  label: isPlaying
                      ? '$title, ${context.l10n.nowPlaying}'
                      : null,
                ),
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

class _PlayingBadge extends StatelessWidget {
  const _PlayingBadge();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(color: Colors.black87, shape: BoxShape.circle),
    child: Padding(
      padding: EdgeInsets.all(6),
      child: Icon(Icons.graphic_eq_rounded, size: 20, color: Colors.white),
    ),
  );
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
