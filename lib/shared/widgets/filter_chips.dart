import 'package:material_ui/material_ui.dart';

/// Mutually exclusive filters in one horizontally scrolling row, which keeps the
/// selected one in view.
class FilterChips<T> extends StatefulWidget {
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
  State<FilterChips<T>> createState() => _FilterChipsState<T>();
}

class _FilterChipsState<T> extends State<FilterChips<T>> {
  final _scroll = ScrollController();
  final _selectedChip = GlobalKey();

  @override
  void initState() {
    super.initState();
    _reveal(Duration.zero);
  }

  @override
  void didUpdateWidget(FilterChips<T> previous) {
    super.didUpdateWidget(previous);
    if (previous.selected == widget.selected) return;
    _reveal(
      MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 200),
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _reveal(Duration duration) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final chip = _selectedChip.currentContext?.findRenderObject();
        if (chip == null || !_scroll.hasClients) return;
        // Scrolls this row only, not the page around it.
        _scroll.position.ensureVisible(
          chip,
          alignment: .5,
          duration: duration,
          curve: Curves.easeOut,
        );
      });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    controller: _scroll,
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: Row(
      spacing: 8,
      children: [
        for (final option in widget.options)
          KeyedSubtree(
            key: option.value == widget.selected ? _selectedChip : null,
            child: ChoiceChip(
              label: Text(option.label),
              selected: option.value == widget.selected,
              onSelected: (_) => widget.onSelected(option.value),
            ),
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
