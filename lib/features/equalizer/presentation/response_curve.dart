import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/audio_engine_provider.dart';
import '../../../shared/localization.dart';
import '../domain/equalizer_response.dart';
import '../domain/equalizer_state.dart';

/// Draws the gain that the bands add together at each frequency, as the engine
/// applies it to the open file.
class ResponseCurve extends ConsumerWidget {
  const ResponseCurve({
    super.key,
    required this.bands,
    required this.isActive,
    this.selectedBand,
  });
  final List<EqualizerBand> bands;

  /// Whether the equalizer is on; the curve is muted otherwise.
  final bool isActive;
  final int? selectedBand;

  /// The rate drawn before any file has opened.
  static const _defaultRate = 48000;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Semantics(
      image: true,
      label: context.l10n.responseCurve,
      child: RepaintBoundary(
        child: CustomPaint(
          size: const Size(double.infinity, 144),
          painter: _CurvePainter(
            bands: bands,
            sampleRate: ref.watch(equalizerRateProvider).value ?? _defaultRate,
            selectedBand: selectedBand,
            curveColor: isActive
                ? theme.colorScheme.primary
                : theme.colorScheme.outline,
            pointColor: theme.colorScheme.surfaceContainerLow,
            gridColor: theme.colorScheme.outlineVariant,
            labelStyle: theme.textTheme.labelSmall!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _CurvePainter extends CustomPainter {
  _CurvePainter({
    required this.bands,
    required this.sampleRate,
    required this.selectedBand,
    required this.curveColor,
    required this.pointColor,
    required this.gridColor,
    required this.labelStyle,
  });
  final List<EqualizerBand> bands;
  final int sampleRate;
  final int? selectedBand;
  final Color curveColor, pointColor, gridColor;
  final TextStyle labelStyle;

  static const _labels = [(100.0, '100'), (1000.0, '1k'), (10000.0, '10k')];
  static const _labelHeight = 20.0;

  @override
  void paint(Canvas canvas, Size size) {
    final frequencies = audibleFrequencies(max(2, size.width ~/ 2));
    final gains = equalizerResponse(bands, frequencies, sampleRate: sampleRate);
    final points = equalizerResponse(bands, [
      for (final band in bands) band.frequency,
    ], sampleRate: sampleRate);
    final highest = [...gains, ...points].map((gain) => gain.abs()).reduce(max);
    final range = max(maxBandGain, highest) + 3;
    final middle = (size.height - _labelHeight) / 2;

    double x(double frequency) =>
        size.width * log(frequency / 20) / log(20000 / 20);
    double y(double gain) => middle * (1 - gain / range);

    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    void label(String text, Offset Function(Size size) position) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, position(painter.size));
      painter.dispose();
    }

    for (final gain in [maxBandGain, 0.0, -maxBandGain]) {
      canvas.drawLine(Offset(0, y(gain)), Offset(size.width, y(gain)), grid);
      if (gain == 0) continue;
      label(
        '${gain > 0 ? '+' : '−'}${maxBandGain.round()}',
        (text) => Offset(size.width - text.width - 4, y(gain) + 2),
      );
    }
    for (final (frequency, name) in _labels) {
      canvas.drawLine(
        Offset(x(frequency), 0),
        Offset(x(frequency), 2 * middle),
        grid,
      );
      label(
        name,
        (text) => Offset(x(frequency) - text.width / 2, 2 * middle + 2),
      );
    }

    final curve = Path()..moveTo(0, y(gains.first));
    for (final (index, frequency) in frequencies.indexed) {
      curve.lineTo(x(frequency), y(gains[index]));
    }
    final area = Path.from(curve)
      ..lineTo(size.width, middle)
      ..lineTo(0, middle)
      ..close();
    canvas
      ..drawPath(area, Paint()..color = curveColor.withValues(alpha: .12))
      ..drawPath(
        curve,
        Paint()
          ..color = curveColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round,
      );
    for (final (index, band) in bands.indexed) {
      final center = Offset(x(band.frequency), y(points[index]));
      final isSelected = index == selectedBand;
      canvas.drawCircle(
        center,
        isSelected ? 7 : 4,
        Paint()..color = curveColor,
      );
      if (!isSelected) {
        canvas.drawCircle(center, 2, Paint()..color = pointColor);
      }
    }
  }

  @override
  bool shouldRepaint(_CurvePainter previous) =>
      !listEquals(previous.bands, bands) ||
      previous.sampleRate != sampleRate ||
      previous.selectedBand != selectedBand ||
      previous.curveColor != curveColor ||
      previous.pointColor != pointColor ||
      previous.gridColor != gridColor ||
      previous.labelStyle != labelStyle;
}
