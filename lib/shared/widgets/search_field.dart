import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../localization.dart';
import 'common.dart';

/// Pill search input. Callers listen to [controller] for query changes.
class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.controller, required this.hint});
  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const pill = BorderRadius.all(Radius.circular(999));
    final idle = OutlineInputBorder(
      borderRadius: pill,
      borderSide: colors.surfaceBorder,
    );
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => Semantics(
        // The placeholder leaves the semantics tree once there is a query.
        label: value.text.isEmpty ? null : hint,
        child: TextField(
          controller: controller,
          textInputAction: TextInputAction.search,
          inputFormatters: [LengthLimitingTextInputFormatter(200)],
          onSubmitted: (_) => closeKeyboard(),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: colors.onSurfaceVariant),
            fillColor: colors.surfaceContainerLow,
            border: idle,
            enabledBorder: idle,
            focusedBorder: OutlineInputBorder(
              borderRadius: pill,
              borderSide: BorderSide(color: colors.primary, width: 1.5),
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: colors.onSurfaceVariant,
            ),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: context.l10n.clearSearch,
                    onPressed: controller.clear,
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
      ),
    );
  }
}
