import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_page.dart';
import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/centered_slider_track.dart';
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
    final media = MediaQuery.of(context);
    final compact = media.size.height - media.padding.vertical < 500;
    final safeWidth = media.size.width - media.padding.horizontal;
    final showToolbarControls = compact && safeWidth >= 500;
    final scrollActions = compact || media.textScaler.scale(14) > 21;
    final bandWidgets = [
      for (var i = 0; i < bands.length; i++)
        _EqualizerBand(
          key: ValueKey('eq-band-row-$i'),
          compact: compact,
          label: bands[i],
          gain: state.gains[i],
          index: i,
          onChanged: (value) => controller.setBand(i, value),
        ),
    ];
    final equalizerActions = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final reset = OutlinedButton(
                key: const ValueKey('reset-equalizer'),
                onPressed:
                    state.gains.every((gain) => gain == 0) &&
                        state.automaticPreamp
                    ? null
                    : controller.resetEq,
                child: Text(l.reset, textAlign: TextAlign.center),
              );
              final save = FilledButton(
                key: const ValueKey('save-equalizer'),
                onPressed: () => saveEqualizerPreset(context, ref),
                child: Text(l.savePreset, textAlign: TextAlign.center),
              );
              if (constraints.maxWidth < 320) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [reset, const SizedBox(height: 8), save],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: reset),
                    const SizedBox(width: 12),
                    Expanded(child: save),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
    return SessionPage(
      title: l.equalizer,
      actions: showToolbarControls
          ? [
              Tooltip(
                message: l.activePresetName(
                  presetName(context, state.preset, state),
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: safeWidth * .36),
                  child: TextButton.icon(
                    key: const ValueKey('eq-presets-compact'),
                    onPressed: () => openScreen(context, const PresetsScreen()),
                    icon: const Icon(Icons.tune_rounded),
                    label: Text(
                      presetName(context, state.preset, state),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
              Semantics(
                label: state.eqEnabled ? l.eqEnabled : l.eqDisabled,
                child: Tooltip(
                  message: l.equalizerIntegrationPending,
                  child: Switch(
                    key: const ValueKey('eq-switch-compact'),
                    value: state.eqEnabled,
                    onChanged: null,
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ]
          : const [],
      footer: scrollActions ? null : equalizerActions,
      child: ReadingList(
        maxWidth: 808,
        children: [
          if (!compact) ...[
            Text(l.eqCaption, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
          ],
          Text(
            compact ? l.equalizerDraftNotice : l.equalizerIntegrationPending,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (!showToolbarControls) ...[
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
          ],
          if (!compact) _SoundSectionLabel(l.bands),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 560 &&
                      MediaQuery.textScalerOf(context).scale(14) <= 21) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(children: bandWidgets.take(5).toList()),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: Column(children: bandWidgets.skip(5).toList()),
                        ),
                      ],
                    );
                  }
                  return Column(children: bandWidgets);
                },
              ),
            ),
          ),
          _SoundSectionLabel(l.preamp),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(l.automaticPreamp),
                  subtitle: Text(
                    l.gainInDecibels(state.preamp),
                    style: const TextStyle(
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  value: state.automaticPreamp,
                  onChanged: controller.setAutoPreamp,
                ),
                if (!state.automaticPreamp)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Slider(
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
                  ),
              ],
            ),
          ),
          if (scrollActions) equalizerActions,
        ],
      ),
    );
  }
}

class _SoundSectionLabel extends StatelessWidget {
  const _SoundSectionLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 24, 8, 8),
    child: Semantics(
      header: true,
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          letterSpacing: .6,
        ),
      ),
    ),
  );
}

class _EqualizerBand extends StatelessWidget {
  const _EqualizerBand({
    super.key,
    required this.compact,
    required this.label,
    required this.gain,
    required this.index,
    required this.onChanged,
  });
  final bool compact;
  final String label;
  final double gain;
  final int index;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 2 : 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(label)),
              Text(
                l.signedGainInDecibels(
                  gain > 0 ? '+' : '',
                  gain == 0 ? 0 : gain,
                ),
                style: const TextStyle(
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                tooltip: l.bandGainAdjustment(label, l.gainInDecibels(-.5)),
                color: colors.onSurfaceVariant,
                onPressed: gain <= -12 ? null : () => onChanged(gain - .5),
                icon: const Icon(Icons.remove_rounded),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context)
                      .copyWith(trackShape: const CenteredSliderTrack()),
                  child: Slider(
                    key: ValueKey('eq-band-$index'),
                    value: gain,
                    min: -12,
                    max: 12,
                    divisions: 48,
                    label: l.gainInDecibels(gain == 0 ? 0 : gain),
                    semanticFormatterCallback: (v) =>
                        l.bandGainAnnouncement(label, l.gainInDecibels(v)),
                    onChanged: onChanged,
                  ),
                ),
              ),
              IconButton(
                tooltip: l.bandGainAdjustment(
                  label,
                  l.signedGainInDecibels('+', .5),
                ),
                color: colors.onSurfaceVariant,
                onPressed: gain >= 12 ? null : () => onChanged(gain + .5),
                icon: const Icon(Icons.add_rounded),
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
