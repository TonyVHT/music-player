import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_page.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../application/equalizer_controller.dart';
import 'band_tuning_screen.dart';
import 'bands_card.dart';
import 'presets_screen.dart';
import 'response_curve.dart';

class EqualizerScreen extends ConsumerWidget {
  const EqualizerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(equalizerProvider);
    final setEnabled = ref.read(equalizerProvider.notifier).setEnabled;
    final l = context.l10n;
    final media = MediaQuery.of(context);
    final compact = media.size.height - media.padding.vertical < 500;
    final safeWidth = media.size.width - media.padding.horizontal;
    final showToolbarControls = compact && safeWidth >= 500;
    final scrollActions = compact || hasEnlargedText(context);
    return SessionPage(
      title: l.equalizer,
      actions: showToolbarControls
          ? [
              _PresetButton(state: state, maxWidth: safeWidth * .36),
              Semantics(
                label: state.eqEnabled ? l.eqEnabled : l.eqDisabled,
                child: Switch(
                  key: const ValueKey('eq-switch-compact'),
                  value: state.eqEnabled,
                  onChanged: setEnabled,
                ),
              ),
              const SizedBox(width: 12),
            ]
          : const [],
      footer: scrollActions ? null : const _EqualizerActions(),
      child: ReadingList(
        maxWidth: 808,
        children: [
          if (!compact)
            Text(l.eqCaption, style: Theme.of(context).textTheme.titleMedium),
          if (!showToolbarControls) ...[
            if (!compact) const SizedBox(height: 12),
            Card(
              child: SwitchListTile(
                key: const ValueKey('eq-switch'),
                title: Text(state.eqEnabled ? l.eqEnabled : l.eqDisabled),
                value: state.eqEnabled,
                onChanged: setEnabled,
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
          if (!compact) ...[const _CurveCard(), _SoundSectionLabel(l.bands)],
          BandsCard(compact: compact),
          _SoundSectionLabel(l.preamp),
          const _PreampCard(),
          if (compact)
            Card(child: _TuneBandsTile(onTap: () => _tuneBands(context))),
          if (scrollActions) const _EqualizerActions(),
        ],
      ),
    );
  }
}

class _PresetButton extends StatelessWidget {
  const _PresetButton({required this.state, required this.maxWidth});
  final EqualizerState state;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final name = presetName(context, state.preset, state);
    return Tooltip(
      message: context.l10n.activePresetName(name),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: TextButton.icon(
          key: const ValueKey('eq-presets-compact'),
          onPressed: () => openScreen(context, const PresetsScreen()),
          icon: const Icon(Icons.tune_rounded),
          label: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }
}

class _EqualizerActions extends ConsumerWidget {
  const _EqualizerActions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final canReset = ref.watch(
      equalizerProvider.select(
        (state) =>
            !state.automaticPreamp || !listEquals(state.bands, standardBands),
      ),
    );
    final reset = OutlinedButton(
      key: const ValueKey('reset-equalizer'),
      onPressed: canReset ? ref.read(equalizerProvider.notifier).resetEq : null,
      child: Text(l.reset, textAlign: TextAlign.center),
    );
    final save = FilledButton(
      key: const ValueKey('save-equalizer'),
      onPressed: () => saveEqualizerPreset(context, ref),
      child: Text(l.savePreset, textAlign: TextAlign.center),
    );
    return DockedActions(
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth < 320
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [reset, const SizedBox(height: 8), save],
              )
            : IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: reset),
                    const SizedBox(width: 12),
                    Expanded(child: save),
                  ],
                ),
              ),
      ),
    );
  }
}

class _CurveCard extends ConsumerWidget {
  const _CurveCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (bands, isEnabled) = ref.watch(
      equalizerProvider.select((state) => (state.bands, state.eqEnabled)),
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('tune-bands'),
        onTap: () => _tuneBands(context),
        child: Column(
          children: [
            ResponseCurve(
              bands: bands,
              isActive: isEnabled,
              gainStep: .5,
              onSelected: (index) => _tuneBands(context, index),
              onChanged: ref.read(equalizerProvider.notifier).tuneBand,
            ),
            const _TuneBandsTile(),
          ],
        ),
      ),
    );
  }
}

void _tuneBands(BuildContext context, [int band = 0]) =>
    openScreen(context, BandTuningScreen(initialBand: band));

class _TuneBandsTile extends StatelessWidget {
  const _TuneBandsTile({this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(context.l10n.tuneBands),
    subtitle: Text(context.l10n.tuneBandsBody),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}

class _PreampCard extends ConsumerWidget {
  const _PreampCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(equalizerProvider);
    final controller = ref.read(equalizerProvider.notifier);
    final l = context.l10n;
    return Card(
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
                min: minPreamp,
                max: 0,
                divisions: 48,
                // Negative zero would be announced with a minus sign.
                label: l.gainInDecibels(
                  state.manualPreamp == 0 ? 0 : state.manualPreamp,
                ),
                semanticFormatterCallback: (gain) =>
                    l.preampGainAnnouncement(l.gainInDecibels(gain)),
                onChanged: controller.setPreamp,
              ),
            ),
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
