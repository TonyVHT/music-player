import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/audio_engine_provider.dart';
import '../../../shared/localization.dart';
import '../domain/equalizer_response.dart';
import '../domain/equalizer_state.dart';
import 'equalizer_labels.dart';

/// What a band can be tuned to by hand, in hertz.
double roundFrequency(double frequency) => frequency < 1000
    ? frequency.roundToDouble()
    : (frequency / 10).roundToDouble() * 10;

/// Draws the gain that the bands add together at each frequency, as the engine
/// applies it to the open file. The point of a band can be dragged.
class ResponseCurve extends ConsumerStatefulWidget {
  const ResponseCurve({
    super.key,
    required this.bands,
    required this.isActive,
    required this.onChanged,
    required this.onSelected,
    required this.gainStep,
    this.canMoveFrequency = false,
    this.selectedBand,
  });
  final List<EqualizerBand> bands;

  /// Whether the equalizer is on; the curve is muted otherwise.
  final bool isActive;
  final void Function(int index, EqualizerBand band) onChanged;

  /// Receives the band that was touched, or the closest one.
  final ValueChanged<int> onSelected;
  final double gainStep;
  final bool canMoveFrequency;
  final int? selectedBand;

  @override
  ConsumerState<ResponseCurve> createState() => _ResponseCurveState();
}

class _ResponseCurveState extends ConsumerState<ResponseCurve> {
  /// The rate drawn before any file has opened.
  static const _defaultRate = 48000;

  /// How close to a point a finger takes it. Elsewhere, it scrolls the page.
  static const _reach = 32.0;

  /// How far a finger moves sideways before the frequency follows, so that
  /// changing the gain alone is easy.
  static const _sidewaysSlop = 12.0;

  int? _dragged;

  /// The band before the drag. Changes start from it, so that returning the
  /// finger restores it.
  late EqualizerBand _original;

  /// The chart before the drag, since its scale grows with the curve.
  late _Chart _originalChart;

  /// How far the finger has gone, before rounding and limits.
  double _gainChange = 0, _sideways = 0;

  int get _rate => ref.read(equalizerRateProvider).value ?? _defaultRate;

  _Chart get _chart => _Chart(context.size!, widget.bands, _rate);

  ({int index, double distance}) _closest(Offset position) {
    final points = _chart.points;
    var closest = (index: 0, distance: double.infinity);
    for (final (index, point) in points.indexed) {
      // Of two points in the same place, the selected one is taken.
      final distance =
          (point - position).distance - (index == widget.selectedBand ? 8 : 0);
      if (distance < closest.distance) {
        closest = (index: index, distance: distance);
      }
    }
    return closest;
  }

  void _start(DragDownDetails details) {
    final index = _closest(details.localPosition).index;
    _original = widget.bands[index];
    _originalChart = _chart;
    _gainChange = 0;
    _sideways = 0;
    setState(() => _dragged = index);
    if (widget.canMoveFrequency) widget.onSelected(index);
  }

  void _update(DragUpdateDetails details) {
    final index = _dragged;
    if (index == null) return;
    final chart = _originalChart;
    // A shelf reaches half its gain at its frequency, where its point is.
    _gainChange -= chart.gainOf(details.delta.dy) * (_original.isShelf ? 2 : 1);
    _sideways += details.delta.dx;
    final sideways = _sideways - _sideways.clamp(-_sidewaysSlop, _sidewaysSlop);
    final steps = (_gainChange / widget.gainStep).round();
    final changed = _original.copyWith(
      frequency: widget.canMoveFrequency && sideways != 0
          ? roundFrequency(
              (_original.frequency * chart.ratioOf(sideways)).clamp(
                minBandFrequency,
                maxBandFrequency,
              ),
            )
          : null,
      // Without the traces of adding tenths, which have no exact value.
      gain: steps == 0
          ? null
          : ((_original.gain + steps * widget.gainStep) * 100).roundToDouble() /
                100,
    );
    final limited = changed.copyWith(
      gain: changed.gain.clamp(-maxBandGain, maxBandGain),
    );
    if (limited != widget.bands[index]) widget.onChanged(index, limited);
  }

  void _end() => setState(() => _dragged = null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dragged = _dragged;
    final band = dragged == null ? null : widget.bands[dragged];
    return Semantics(
      image: true,
      label: context.l10n.responseCurve,
      child: RawGestureDetector(
        excludeFromSemantics: true,
        gestures: {
          _PointDragRecognizer:
              GestureRecognizerFactoryWithHandlers<_PointDragRecognizer>(
                _PointDragRecognizer.new,
                (recognizer) => recognizer
                  ..isOnPoint = ((position) =>
                      _closest(position).distance <= _reach)
                  // Half the usual distance, to start before the page scrolls.
                  ..gestureSettings = const DeviceGestureSettings(touchSlop: 5)
                  ..onDown = _start
                  ..onUpdate = _update
                  ..onEnd = ((_) => _end())
                  ..onCancel = _end,
              ),
          TapGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                TapGestureRecognizer.new,
                (recognizer) => recognizer.onTapUp = (details) =>
                    widget.onSelected(_closest(details.localPosition).index),
              ),
        },
        child: RepaintBoundary(
          child: CustomPaint(
            size: const Size(double.infinity, 200),
            painter: _CurvePainter(
              bands: widget.bands,
              sampleRate:
                  ref.watch(equalizerRateProvider).value ?? _defaultRate,
              selectedBand: dragged ?? widget.selectedBand,
              value: band == null
                  ? null
                  : '${frequencyLabel(context, band.frequency)} · '
                        '${gainLabel(context, band.gain)}',
              curveColor: widget.isActive
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
              pointColor: theme.colorScheme.surfaceContainerLow,
              gridColor: theme.colorScheme.outlineVariant,
              labelStyle: theme.textTheme.labelSmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              valueStyle: theme.textTheme.labelLarge!.copyWith(
                color: theme.colorScheme.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Takes only the touches that begin on a point.
class _PointDragRecognizer extends PanGestureRecognizer {
  bool Function(Offset position)? isOnPoint;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      (isOnPoint?.call(event.localPosition) ?? false) &&
      super.isPointerAllowed(event);

  @override
  bool isPointerPanZoomAllowed(PointerPanZoomStartEvent event) => false;
}

/// Where each frequency and gain is drawn.
class _Chart {
  factory _Chart(Size size, List<EqualizerBand> bands, int sampleRate) {
    final frequencies = audibleFrequencies(max(2, size.width ~/ 2));
    final gains = equalizerResponse(bands, frequencies, sampleRate: sampleRate);
    final points = equalizerResponse(bands, [
      for (final band in bands) band.frequency,
    ], sampleRate: sampleRate);
    final highest = [...gains, ...points].map((gain) => gain.abs()).reduce(max);
    return _Chart._(
      size.width,
      (size.height - labelHeight) / 2,
      max(maxBandGain, highest) + 3,
      bands,
      frequencies,
      gains,
      points,
    );
  }

  _Chart._(
    this.width,
    this.middle,
    this.range,
    this._bands,
    this._frequencies,
    this._gains,
    this._pointGains,
  );

  static const labelHeight = 20.0;
  static const _octaves = 20000 / 20;

  final double width, middle, range;
  final List<EqualizerBand> _bands;
  final List<double> _frequencies, _gains, _pointGains;

  double x(double frequency) => width * log(frequency / 20) / log(_octaves);
  double y(double gain) => middle * (1 - gain / range);

  double gainOf(double height) => height * range / middle;
  double ratioOf(double width) => pow(_octaves, width / this.width).toDouble();

  List<Offset> get curve => [
    for (final (index, frequency) in _frequencies.indexed)
      Offset(x(frequency), y(_gains[index])),
  ];

  /// One for each band.
  List<Offset> get points => [
    for (final (index, band) in _bands.indexed)
      Offset(x(band.frequency), y(_pointGains[index])),
  ];
}

class _CurvePainter extends CustomPainter {
  _CurvePainter({
    required this.bands,
    required this.sampleRate,
    required this.selectedBand,
    required this.value,
    required this.curveColor,
    required this.pointColor,
    required this.gridColor,
    required this.labelStyle,
    required this.valueStyle,
  });
  final List<EqualizerBand> bands;
  final int sampleRate;
  final int? selectedBand;

  /// Describes the band being dragged.
  final String? value;
  final Color curveColor, pointColor, gridColor;
  final TextStyle labelStyle, valueStyle;

  static const _labels = [(100.0, '100'), (1000.0, '1k'), (10000.0, '10k')];

  @override
  void paint(Canvas canvas, Size size) {
    final chart = _Chart(size, bands, sampleRate);
    final _Chart(:middle, :x, :y) = chart;

    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    void label(
      String text,
      Offset Function(Size size) position, [
      TextStyle? style,
    ]) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style ?? labelStyle),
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

    final curve = Path()..addPolygon(chart.curve, false);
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
    for (final (index, center) in chart.points.indexed) {
      final isSelected = index == selectedBand;
      canvas.drawCircle(
        center,
        isSelected ? 9 : 6,
        Paint()..color = curveColor,
      );
      if (!isSelected) {
        canvas.drawCircle(center, 4, Paint()..color = pointColor);
      }
    }
    if (value case final value?) {
      label(value, (_) => Offset(12, y(maxBandGain) + 2), valueStyle);
    }
  }

  @override
  bool shouldRepaint(_CurvePainter previous) =>
      !listEquals(previous.bands, bands) ||
      previous.sampleRate != sampleRate ||
      previous.selectedBand != selectedBand ||
      previous.value != value ||
      previous.curveColor != curveColor ||
      previous.pointColor != pointColor ||
      previous.gridColor != gridColor ||
      previous.labelStyle != labelStyle ||
      previous.valueStyle != valueStyle;
}
