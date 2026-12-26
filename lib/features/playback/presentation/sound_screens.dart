import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_page.dart';
import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/input_sheet.dart';
import '../../equalizer/application/built_in_presets.dart';
import '../../equalizer/application/equalizer_controller.dart';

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
  if (ref.read(equalizerProvider).presets.length >= 20) {
    notice(context, l.presetLimit);
    return;
  }
  final name = await askName(
    context,
    title: l.savePreset,
    existingNames: ref.read(equalizerProvider).presets.map((p) => p.name),
  );
  if (!context.mounted || name == null) return;
  final saved = ref.read(equalizerProvider.notifier).savePreset(name);
  notice(context, saved ? l.operationComplete : l.presetLimit);
}

class EqualizerScreen extends ConsumerWidget {
  const EqualizerScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(equalizerProvider);
    final controller = ref.read(equalizerProvider.notifier);
    final l = context.l10n;
    const bands = [
      '31 Hz',
      '62 Hz',
      '125 Hz',
      '250 Hz',
      '500 Hz',
      '1 kHz',
      '2 kHz',
      '4 kHz',
      '8 kHz',
      '16 kHz',
    ];
    return SessionPage(
      title: l.equalizer,
      child: ReadingList(
        children: [
          SectionTitle(l.eqCaption),
          Text(l.equalizerIntegrationPending),
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile(
              key: const ValueKey('eq-switch'),
              title: Text(state.eqEnabled ? l.eqEnabled : l.eqDisabled),
              value: state.eqEnabled,
              onChanged: null,
            ),
          ),
          Card(
            child: ListTile(
              title: Text(l.presets),
              subtitle: Text(presetName(context, state.preset, state)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => openScreen(context, const PresetsScreen()),
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < bands.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(bands[i])),
                      Text(
                        l.signedGainInDecibels(
                          state.gains[i] > 0 ? '+' : '',
                          state.gains[i] == 0 ? 0 : state.gains[i],
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        tooltip: l.bandGainAdjustment(
                          bands[i],
                          l.gainInDecibels(-.5),
                        ),
                        onPressed: state.gains[i] <= -12
                            ? null
                            : () => controller.setBand(i, state.gains[i] - .5),
                        icon: const Icon(Icons.remove_rounded),
                      ),
                      Expanded(
                        child: Slider(
                          key: ValueKey('eq-band-$i'),
                          value: state.gains[i],
                          min: -12,
                          max: 12,
                          divisions: 48,
                          label: l.gainInDecibels(
                            state.gains[i] == 0 ? 0 : state.gains[i],
                          ),
                          semanticFormatterCallback: (v) =>
                              l.bandGainAnnouncement(
                                bands[i],
                                l.gainInDecibels(v),
                              ),
                          onChanged: (value) => controller.setBand(i, value),
                        ),
                      ),
                      IconButton(
                        tooltip: l.bandGainAdjustment(
                          bands[i],
                          l.signedGainInDecibels('+', .5),
                        ),
                        onPressed: state.gains[i] >= 12
                            ? null
                            : () => controller.setBand(i, state.gains[i] + .5),
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          SectionTitle(l.preamp),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.automaticPreamp),
            subtitle: Text(l.gainInDecibels(state.preamp)),
            value: state.automaticPreamp,
            onChanged: controller.setAutoPreamp,
          ),
          if (!state.automaticPreamp)
            Slider(
              value: state.manualPreamp,
              min: -12,
              max: 0,
              divisions: 24,
              label: l.gainInDecibels(
                state.manualPreamp == 0 ? 0 : state.manualPreamp,
              ),
              semanticFormatterCallback: (v) =>
                  l.preampGainAnnouncement(l.gainInDecibels(v)),
              onChanged: controller.setPreamp,
            ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              OutlinedButton.icon(
                onPressed: controller.resetEq,
                icon: const Icon(Icons.restart_alt_rounded),
                label: Text(l.reset),
              ),
              FilledButton.icon(
                onPressed: () => saveEqualizerPreset(context, ref),
                icon: const Icon(Icons.bookmark_add_outlined),
                label: Text(l.savePreset),
              ),
            ],
          ),
        ],
      ),
    );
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
      notice(context, l.operationComplete);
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
