import 'package:material_ui/material_ui.dart';

/// A bipolar gain track: only the interval between zero and the thumb is filled.
class CenteredSliderTrack extends SliderTrackShape with BaseSliderTrackShape {
  const CenteredSliderTrack();

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    required TextDirection textDirection,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final track = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    if (track.isEmpty) return;
    final inactive = Color.lerp(
      sliderTheme.disabledInactiveTrackColor,
      sliderTheme.inactiveTrackColor,
      enableAnimation.value,
    )!;
    final active = Color.lerp(
      sliderTheme.disabledActiveTrackColor,
      sliderTheme.activeTrackColor,
      enableAnimation.value,
    )!;
    final paint = Paint()
      ..strokeWidth = track.height
      ..strokeCap = StrokeCap.round
      ..color = inactive;
    context.canvas.drawLine(track.centerLeft, track.centerRight, paint);
    if ((thumbCenter.dx - track.center.dx).abs() > .1) {
      context.canvas.drawLine(
        track.center,
        Offset(thumbCenter.dx, track.center.dy),
        paint..color = active,
      );
    }
    context.canvas.drawLine(
      track.center.translate(0, -5),
      track.center.translate(0, 5),
      paint
        ..color = active
        ..strokeWidth = 1,
    );
  }
}
