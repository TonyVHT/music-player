import 'package:material_ui/material_ui.dart';

/// Mutually exclusive filters in one horizontally scrolling row.
class FilterChips<T> extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });
  final List<({T value, String label})> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: Row(
      spacing: 8,
      children: [
        for (final option in options)
          ChoiceChip(
            label: Text(option.label),
            selected: option.value == selected,
            onSelected: (_) => onSelected(option.value),
          ),
      ],
    ),
  );
}

/// Equal-width filters that stack when enlarged labels need more space.
class FilterSegments<T> extends StatelessWidget {
  const FilterSegments({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });
  final List<({T value, String label})> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final labelStyle = theme.textTheme.labelLarge!;
    final measurement = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    var labelWidth = 0.0;
    for (final option in options) {
      measurement.text = TextSpan(text: option.label, style: labelStyle);
      measurement.layout();
      if (measurement.width > labelWidth) labelWidth = measurement.width;
    }
    measurement.dispose();
    final minimumWidth = labelWidth + 24;
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final available = constraints.maxWidth - 10;
            final stacked = available / options.length < minimumWidth;
            final buttons = [
              for (final option in options)
                MergeSemantics(
                  child: Semantics(
                    selected: option.value == selected,
                    child: TextButton(
                      onPressed: () => onSelected(option.value),
                      style: TextButton.styleFrom(
                        textStyle: labelStyle,
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        backgroundColor: option.value == selected
                            ? colors.surfaceContainerHighest
                            : Colors.transparent,
                        foregroundColor: option.value == selected
                            ? colors.onSurface
                            : colors.onSurfaceVariant,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        option.label,
                        softWrap: false,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
            ];
            final row = Row(
              children: [for (final button in buttons) Expanded(child: button)],
            );
            return DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(stacked ? 24 : 28),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: available < minimumWidth
                    ? SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SizedBox(
                          width: minimumWidth * options.length,
                          child: row,
                        ),
                      )
                    : stacked
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: buttons,
                      )
                    : row,
              ),
            );
          },
        ),
      ),
    );
  }
}
