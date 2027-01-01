import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/localization.dart';
import '../../../shared/widgets/centered_slider_track.dart';
import '../application/equalizer_controller.dart';
import 'equalizer_labels.dart';

/// Gain rows share the available width only at ordinary text sizes.
bool hasEnlargedText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(14) > 21;

class BandsCard extends ConsumerWidget {
  const BandsCard({super.key, required this.compact});
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(equalizerProvider.select((s) => s.bands));
    final controller = ref.read(equalizerProvider.notifier);
    final bands = [
      for (final (index, band) in settings.indexed)
        _BandRow(
          key: ValueKey('eq-band-row-$index'),
          compact: compact,
          label: frequencyLabel(context, band.frequency),
          gain: band.gain,
          index: index,
          onChanged: (gain) => controller.setBand(index, gain),
        ),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 560 || hasEnlargedText(context)) {
              return Column(children: bands);
            }
            final half = bands.length ~/ 2;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Column(children: bands.sublist(0, half))),
                const SizedBox(width: 24),
                Expanded(child: Column(children: bands.sublist(half))),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BandRow extends StatelessWidget {
  const _BandRow({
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
                gainLabel(context, gain),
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
                onPressed: gain <= -maxBandGain
                    ? null
                    : () => onChanged(gain - .5),
                icon: const Icon(Icons.remove_rounded),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context)
                      .copyWith(trackShape: const CenteredSliderTrack()),
                  child: Slider(
                    key: ValueKey('eq-band-$index'),
                    value: gain,
                    min: -maxBandGain,
                    max: maxBandGain,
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
                onPressed: gain >= maxBandGain
                    ? null
                    : () => onChanged(gain + .5),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
