import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/persistence_notice.dart';
import '../../../app/session_page.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/input_sheet.dart';
import '../application/built_in_presets.dart';
import '../application/equalizer_controller.dart';

String presetName(BuildContext context, String id, EqualizerState state) {
  final l = context.l10n;
  if (id.isEmpty) return l.customAdjustment;
  for (final preset in state.presets) {
    if (preset.id == id) return preset.name;
  }
  return switch (id) {
    'flat' => l.flat,
    'Rock' => l.rockPreset,
    'Pop' => l.popPreset,
    'Jazz' => l.jazzPreset,
    'Electronic' => l.electronicPreset,
    'Hip-hop' => l.hipHopPreset,
    'classical' => l.classical,
    'bassBoost' => l.bassBoost,
    'trebleBoost' => l.trebleBoost,
    'vocal' => l.vocal,
    _ => id,
  };
}

Future<void> saveEqualizerPreset(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  if (ref.read(equalizerProvider).presets.length >= maxCustomPresets) {
    notice(context, l.presetLimit(maxCustomPresets));
    return;
  }
  final name = await askName(
    context,
    title: l.savePreset,
    existingNames: ref.read(equalizerProvider).presets.map((p) => p.name),
  );
  if (!context.mounted || name == null) return;
  final saved = ref.read(equalizerProvider.notifier).savePreset(name);
  if (saved) {
    noticeComplete(context, ref);
  } else {
    notice(context, l.presetLimit(maxCustomPresets));
  }
}

class PresetsScreen extends ConsumerWidget {
  const PresetsScreen({super.key});
  Future<void> _actions(
    BuildContext context,
    WidgetRef ref,
    EqualizerPreset preset,
  ) async {
    final l = context.l10n;
    final action = await chooseOption(context, preset.name, [
      (value: 'update', label: l.updatePreset, icon: Icons.save_outlined),
      (value: 'rename', label: l.rename, icon: Icons.edit_outlined),
      (value: 'delete', label: l.delete, icon: Icons.delete_outline_rounded),
    ]);
    if (!context.mounted || action == null) return;
    if (action == 'update') {
      ref.read(equalizerProvider.notifier).updatePreset(preset.id);
      noticeComplete(context, ref);
    } else if (action == 'rename') {
      final name = await askName(
        context,
        title: l.rename,
        initialValue: preset.name,
        existingNames: ref
            .read(equalizerProvider)
            .presets
            .where((p) => p.id != preset.id)
            .map((p) => p.name),
      );
      if (!context.mounted || name == null) return;
      ref.read(equalizerProvider.notifier).renamePreset(preset.id, name);
    } else {
      final confirmed = await confirmAction(
        context,
        l.delete,
        l.deletePresetBody,
      );
      if (!context.mounted || !confirmed) return;
      ref.read(equalizerProvider.notifier).deletePreset(preset.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(equalizerProvider);
    final l = context.l10n;
    return SessionPage(
      title: l.presets,
      child: ReadingList(
        children: [
          SectionTitle(l.builtInPresets),
          for (final id in builtInGains.keys)
            ListTile(
              title: Text(presetName(context, id, state)),
              trailing: state.preset == id
                  ? const Icon(Icons.check_circle_outline_rounded)
                  : null,
              selected: state.preset == id,
              onTap: () =>
                  ref.read(equalizerProvider.notifier).selectPreset(id),
            ),
          SectionTitle(l.customPresets),
          if (state.presets.isEmpty) Text(l.emptyCustomPresets),
          for (final preset in state.presets)
            ListTile(
              title: Text(preset.name),
              selected: state.preset == preset.id,
              leading: Icon(
                state.preset == preset.id
                    ? Icons.check_circle_outline_rounded
                    : Icons.bookmark_outline_rounded,
              ),
              trailing: IconButton(
                tooltip: l.more,
                icon: const Icon(Icons.more_horiz_rounded),
                onPressed: () => _actions(context, ref, preset),
              ),
              onLongPress: () => _actions(context, ref, preset),
              onTap: () =>
                  ref.read(equalizerProvider.notifier).selectPreset(preset.id),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => saveEqualizerPreset(context, ref),
            icon: const Icon(Icons.add_rounded),
            label: Text(l.savePreset),
          ),
        ],
      ),
    );
  }
}
