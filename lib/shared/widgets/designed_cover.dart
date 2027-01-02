import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/music/cover.dart';

extension CoverColorValue on CoverColor {
  Color get value => switch (this) {
    CoverColor.gray => const Color(0xFF55555C),
    CoverColor.red => const Color(0xFFB24A45),
    CoverColor.orange => const Color(0xFFBD6E3A),
    CoverColor.yellow => const Color(0xFFAF9035),
    CoverColor.green => const Color(0xFF4F8F55),
    CoverColor.teal => const Color(0xFF3B8C88),
    CoverColor.blue => const Color(0xFF3F78B0),
    CoverColor.indigo => const Color(0xFF5257A8),
    CoverColor.purple => const Color(0xFF80519F),
    CoverColor.pink => const Color(0xFFB04F80),
  };
}

/// A cover of one color with a record or a flat shape on it.
class DesignedCoverArt extends StatelessWidget {
  const DesignedCoverArt({
    super.key,
    required this.design,
    required this.color,
  });
  final CoverDesign design;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _CoverPainter(design, color),
    child: const SizedBox.expand(),
  );
}

class _CoverPainter extends CustomPainter {
  const _CoverPainter(this.design, this.color);
  final CoverDesign design;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      paintDesignedCover(canvas, size, design, color);

  @override
  bool shouldRepaint(_CoverPainter previous) =>
      previous.design != design || previous.color != color;
}

/// With [isBehindText], nothing in the cover is bright enough to hide white
/// text over it.
void paintDesignedCover(
  Canvas canvas,
  Size size,
  CoverDesign design,
  Color color, {
  bool isBehindText = false,
}) {
  final side = size.shortestSide;
  canvas
    ..save()
    ..clipRect(Offset.zero & size)
    ..drawColor(color, BlendMode.src);
  final light = Paint()..color = Colors.white.withValues(alpha: .22);
  final dark = Paint()..color = Colors.black.withValues(alpha: .2);
  Offset at(double x, double y) => Offset(side * x, side * y);
  switch (design) {
    case CoverDesign.disc:
      _paintRecord(
        canvas,
        at(.5, .5),
        side,
        label: isBehindText ? const Color(0xFF3A3A40) : const Color(0xFFA1A1AA),
      );
    case CoverDesign.arcs:
      final arc = Paint()..color = Colors.white.withValues(alpha: .1);
      for (final radius in const [.95, .68, .41]) {
        canvas.drawCircle(at(0, 1), side * radius, arc);
      }
    case CoverDesign.bars:
      const heights = [.24, .46, .34, .16];
      for (final (index, height) in heights.indexed) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: at(.275 + index * .15, .5),
              width: side * .08,
              height: side * height,
            ),
            Radius.circular(side * .04),
          ),
          light,
        );
      }
    case CoverDesign.horizon:
      canvas
        ..save()
        ..clipRect(at(0, 0) & Size(side, side * .62))
        ..drawCircle(at(.5, .62), side * .26, light)
        ..restore()
        ..drawRect(at(0, .62) & Size(side, side * .38), dark);
    case CoverDesign.diagonal:
      canvas.drawPath(
        Path()..addPolygon([at(1, 0), at(1, 1), at(0, 1)], true),
        dark,
      );
    case CoverDesign.dots:
      for (final x in const [.28, .5, .72]) {
        for (final y in const [.28, .5, .72]) {
          canvas.drawCircle(at(x, y), side * .055, light);
        }
      }
  }
  canvas.restore();
}

void _paintRecord(
  Canvas canvas,
  Offset center,
  double side, {
  required Color label,
}) {
  const vinyl = Color(0xFF101012);
  final radius = side * .4;
  canvas.drawCircle(center, radius, Paint()..color = vinyl);
  // Too fine to see on the covers of a list.
  if (side >= 96) {
    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = side * .002
      ..color = Colors.white.withValues(alpha: .07);
    for (var at = .5; at < 1; at += .045) {
      canvas.drawCircle(center, radius * at, groove);
    }
  }
  // Light reflected by the grooves on two opposite sides.
  const clear = Color(0x00FFFFFF), shine = Color(0x2EFFFFFF);
  canvas
    ..drawCircle(
      center,
      radius,
      Paint()
        ..shader = const SweepGradient(
          colors: [clear, shine, clear, clear, shine, clear, clear],
          stops: [.02, .11, .2, .52, .61, .7, 1],
          transform: GradientRotation(math.pi),
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    )
    // Separates the edge from a dark cover.
    ..drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = side * .003
        ..color = Colors.white.withValues(alpha: .1),
    )
    ..drawCircle(center, radius * .38, Paint()..color = vinyl)
    ..drawCircle(center, radius * .29, Paint()..color = label)
    ..drawCircle(center, radius * .035, Paint()..color = vinyl);
}
