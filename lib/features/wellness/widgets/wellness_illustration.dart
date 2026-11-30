import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/wellness_category.dart';

/// Ilustración vectorial plana por categoría (sin degradados, brillo ni 3D).
class WellnessIllustration extends StatelessWidget {
  const WellnessIllustration({
    super.key,
    required this.category,
    this.size = 56,
  });

  final WellnessCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final accent = category.accentColor(context);
    final surface = category.surfaceColor(context);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: EdgeInsets.all(size * 0.18),
          child: CustomPaint(
            painter: _WellnessCategoryPainter(
              category: category,
              accent: accent,
              surface: surface,
            ),
          ),
        ),
      ),
    );
  }
}

class _WellnessCategoryPainter extends CustomPainter {
  const _WellnessCategoryPainter({
    required this.category,
    required this.accent,
    required this.surface,
  });

  final WellnessCategory category;
  final Color accent;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.0, w * 0.08)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fill = Paint()
      ..color = accent
      ..style = PaintingStyle.fill;

    switch (category) {
      case WellnessCategory.hydration:
        final drop = Path()
          ..moveTo(w * 0.5, h * 0.08)
          ..cubicTo(w * 0.82, h * 0.46, w * 0.84, h * 0.86, w * 0.5, h * 0.90)
          ..cubicTo(w * 0.16, h * 0.86, w * 0.18, h * 0.46, w * 0.5, h * 0.08)
          ..close();
        canvas.drawPath(drop, stroke);
        // Línea horizontal interior indicando nivel plano.
        canvas.drawLine(
          Offset(w * 0.30, h * 0.64),
          Offset(w * 0.70, h * 0.64),
          stroke,
        );

      case WellnessCategory.training:
        // Mancuerna geométrica limpia.
        canvas.drawLine(
          Offset(w * 0.24, h * 0.50),
          Offset(w * 0.76, h * 0.50),
          stroke,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.10, h * 0.28, w * 0.14, h * 0.44),
            Radius.circular(w * 0.05),
          ),
          fill,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.76, h * 0.28, w * 0.14, h * 0.44),
            Radius.circular(w * 0.05),
          ),
          fill,
        );
        canvas.drawLine(
          Offset(w * 0.28, h * 0.36),
          Offset(w * 0.28, h * 0.64),
          stroke,
        );
        canvas.drawLine(
          Offset(w * 0.72, h * 0.36),
          Offset(w * 0.72, h * 0.64),
          stroke,
        );

      case WellnessCategory.rest:
        // Media luna geométrica plana sin efectos.
        final outer = Path()
          ..addOval(
            Rect.fromCircle(
              center: Offset(w * 0.48, h * 0.50),
              radius: w * 0.34,
            ),
          );
        final cutout = Path()
          ..addOval(
            Rect.fromCircle(
              center: Offset(w * 0.62, h * 0.40),
              radius: w * 0.28,
            ),
          );
        final crescent = Path.combine(PathOperation.difference, outer, cutout);
        canvas.drawPath(crescent, fill);
        canvas.drawLine(
          Offset(w * 0.20, h * 0.88),
          Offset(w * 0.80, h * 0.88),
          stroke,
        );

      case WellnessCategory.recovery:
        // Escudo / arco de pausa restauradora.
        final arc = Rect.fromLTWH(w * 0.16, h * 0.16, w * 0.68, h * 0.68);
        canvas.drawArc(arc, math.pi * 0.15, math.pi * 1.55, false, stroke);
        // Cruz sencilla de bienestar dentro del círculo abierto.
        canvas.drawLine(
          Offset(w * 0.50, h * 0.34),
          Offset(w * 0.50, h * 0.66),
          stroke,
        );
        canvas.drawLine(
          Offset(w * 0.34, h * 0.50),
          Offset(w * 0.66, h * 0.50),
          stroke,
        );

      case WellnessCategory.mobility:
        // Arco angular de amplitud articular.
        final pivot = Offset(w * 0.26, h * 0.74);
        canvas.drawLine(pivot, Offset(w * 0.84, h * 0.74), stroke);
        canvas.drawLine(pivot, Offset(w * 0.64, h * 0.20), stroke);
        canvas.drawCircle(pivot, w * 0.07, fill);
        canvas.drawArc(
          Rect.fromCircle(center: pivot, radius: w * 0.34),
          -math.pi * 0.35,
          math.pi * 0.35,
          false,
          stroke,
        );

      case WellnessCategory.dailyActivity:
        // Trayectoria escalonada ascendente de actividad diaria.
        final steps = Path()
          ..moveTo(w * 0.14, h * 0.78)
          ..lineTo(w * 0.38, h * 0.78)
          ..lineTo(w * 0.38, h * 0.54)
          ..lineTo(w * 0.62, h * 0.54)
          ..lineTo(w * 0.62, h * 0.30)
          ..lineTo(w * 0.86, h * 0.30);
        canvas.drawPath(steps, stroke);
        canvas.drawCircle(Offset(w * 0.86, h * 0.18), w * 0.06, fill);
    }
  }

  @override
  bool shouldRepaint(covariant _WellnessCategoryPainter oldDelegate) =>
      oldDelegate.category != category ||
      oldDelegate.accent != accent ||
      oldDelegate.surface != surface;
}
