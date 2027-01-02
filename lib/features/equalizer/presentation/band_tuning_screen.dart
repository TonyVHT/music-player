import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_page.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/centered_slider_track.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/filter_chips.dart';
import '../application/equalizer_controller.dart';
import 'equalizer_labels.dart';
import 'reset_equalizer_button.dart';
import 'response_curve.dart';

/// Edits every property of one band at a time, with finer steps than the list
/// of bands.
class BandTuningScreen extends ConsumerStatefulWidget {
  const BandTuningScreen({super.key, this.initialBand = 0});
  final int initialBand;

  @override
  ConsumerState<BandTuningScreen> createState() => _BandTuningScreenState();
}

class _BandTuningScreenState extends ConsumerState<BandTuningScreen> {
  late int _selected = widget.initialBand;

  void _change(EqualizerBand band) =>
      ref.read(equalizerProvider.notifier).tuneBand(_selected, band);

  @override
  Widget build(BuildContext context) {
    final (bands, isEnabled) = ref.watch(
      equalizerProvider.select((state) => (state.bands, state.eqEnabled)),
    );
    final l = context.l10n;
    final band = bands[_selected];
    final isFirst = _selected == 0;
    return SessionPage(
      title: l.tuneBands,
      child: ReadingList(
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: ResponseCurve(
              bands: bands,
              isActive: isEnabled,
              selectedBand: _selected,
              gainStep: .1,
              canMoveFrequency: true,
              onSelected: (index) => setState(() => _selected = index),
              onChanged: ref.read(equalizerProvider.notifier).tuneBand,
            ),
          ),
          const SizedBox(height: 12),
          FilterChips(
            options: [
              for (final (index, band) in bands.indexed)
                (value: index, label: frequencyLabel(context, band.frequency)),
            ],
            selected: _selected,
            onSelected: (index) => setState(() => _selected = index),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  _LogarithmicSlider(
                    key: const ValueKey('band-frequency'),
                    name: l.bandFrequency,
                    label: (value) => frequencyLabel(context, value),
                    value: band.frequency,
                    min: minBandFrequency,
                    max: maxBandFrequency,
                    round: roundFrequency,
                    onChanged: (frequency) =>
                        _change(band.copyWith(frequency: frequency)),
                  ),
                  _TuningSlider(
                    key: const ValueKey('band-gain'),
                    name: l.bandGain,
                    label: (value) => gainLabel(context, value),
                    value: band.gain,
                    min: -maxBandGain,
                    max: maxBandGain,
                    divisions: 240,
                    trackShape: const CenteredSliderTrack(),
                    onChanged: (gain) => _change(
                      band.copyWith(gain: (gain * 10).roundToDouble() / 10),
                    ),
                  ),
                  _LogarithmicSlider(
                    key: const ValueKey('band-q'),
                    name: l.bandWidth,
                    label: l.qFactor,
                    value: band.q,
                    min: minBandQ,
                    max: maxBandQ,
                    round: (value) => (value * 100).roundToDouble() / 100,
                    onChanged: (q) => _change(band.copyWith(q: q)),
                  ),
                  if (isFirst || _selected == bands.length - 1)
                    SwitchListTile(
                      key: const ValueKey('band-shelf'),
                      title: Text(isFirst ? l.shelfBelow : l.shelfAbove),
                      value: band.isShelf,
                      onChanged: (isShelf) => _change(
                        band.copyWith(
                          isShelf: isShelf,
                          q: isShelf
                              ? EqualizerBand.shelfQ
                              : EqualizerBand.standardQ,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          EqualButtons(
            first: OutlinedButton(
              key: const ValueKey('reset-band'),
              style: EqualButtons.style,
              onPressed: band == standardBands[_selected]
                  ? null
                  : () => _change(standardBands[_selected]),
              child: Text(l.resetBand, textAlign: TextAlign.center),
            ),
            second: ResetEqualizerButton(
              label: l.resetAll,
              style: EqualButtons.style,
            ),
          ),
        ],
      ),
    );
  }
}

/// Gives the same space to each octave, as the ear does.
class _LogarithmicSlider extends StatelessWidget {
  const _LogarithmicSlider({
    super.key,
    required this.name,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.round,
    required this.onChanged,
  });
  final String name;
  final String Function(double value) label;
  final double value, min, max;
  final double Function(double value) round;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    double valueAt(double position) =>
        round(min * pow(max / min, position).toDouble());
    return _TuningSlider(
      name: name,
      label: (position) => label(valueAt(position)),
      text: label(value),
      value: log(value / min) / log(max / min),
      min: 0,
      max: 1,
      divisions: 240,
      onChanged: (position) => onChanged(valueAt(position)),
    );
  }
}

class _TuningSlider extends StatelessWidget {
  const _TuningSlider({
    super.key,
    required this.name,
    required this.label,
    this.text,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    this.trackShape,
    required this.onChanged,
  });
  final String name;
  final String Function(double value) label;

  /// The current value, when it is not on a step of the slider.
  final String? text;
  final double value, min, max;
  final int divisions;
  final SliderTrackShape? trackShape;
  final ValueChanged<double> onChanged;

  /// The slider reports the closest step, not the exact current value.
  String _describe(double step) {
    final isCurrent = (step - value).abs() <= (max - min) / divisions / 2;
    return isCurrent ? text ?? label(value) : label(step);
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(child: Text(name)),
            Text(
              text ?? label(value),
              style: const TextStyle(
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
      SliderTheme(
        data: SliderTheme.of(context).copyWith(trackShape: trackShape),
        child: Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          label: _describe(value),
          semanticFormatterCallback: (step) =>
              context.l10n.settingAnnouncement(name, _describe(step)),
          onChanged: onChanged,
        ),
      ),
    ],
  );
}
