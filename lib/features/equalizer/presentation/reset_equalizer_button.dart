import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/localization.dart';
import '../application/equalizer_controller.dart';

/// Returns every band and the preamp to their defaults (BR-12). One touch
/// clears a lot of work, so the button then undoes it until the next change.
class ResetEqualizerButton extends ConsumerWidget {
  const ResetEqualizerButton({super.key, required this.label, this.style});
  final String label;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (canReset, canUndo) = ref.watch(
      equalizerProvider.select(
        (state) => (
          !state.automaticPreamp || !listEquals(state.bands, standardBands),
          state.beforeReset != null,
        ),
      ),
    );
    final controller = ref.read(equalizerProvider.notifier);
    return OutlinedButton(
      key: const ValueKey('reset-equalizer'),
      style: style,
      onPressed: canUndo
          ? controller.undoReset
          : canReset
          ? controller.resetEq
          : null,
      child: Text(
        canUndo ? context.l10n.undo : label,
        textAlign: TextAlign.center,
      ),
    );
  }
}
