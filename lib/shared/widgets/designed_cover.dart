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

/// A flat cover: one color and a single shape in lighter or darker tones.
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

void paintDesignedCover(
  Canvas canvas,
  Size size,
  CoverDesign design,
  Color color,
) {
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
      final isLight = color.computeLuminance() > .5;
      final vinyl = Paint()
        ..color = Colors.black.withValues(alpha: isLight ? .1 : .3);
      final hole = Paint()
        ..color = isLight
            ? Colors.black.withValues(alpha: .5)
            : Colors.white.withValues(alpha: .9);
      canvas
        ..drawCircle(at(.5, .5), side * .32, vinyl)
        ..drawCircle(at(.5, .5), side * .1, Paint()..color = color)
        ..drawCircle(at(.5, .5), side * .02, hole);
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
