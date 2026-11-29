import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import 'dashboard_reading.dart';

/// Silueta de proporciones fijas. Los datos se leen en el selector.
class BodySilhouette extends StatelessWidget {
  const BodySilhouette({super.key, required this.metric, this.fraction});

  final DashboardMetric metric;
  final double? fraction;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final palette = AppColors.of(context);
    final accent = metric.colors(context).accent;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          duration: reduced ? Duration.zero : const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          tween: Tween(end: fraction ?? 0),
          builder: (context, progress, child) => CustomPaint(
            size: const Size(124, 220),
            painter: _SilhouettePainter(
              metric: metric,
              base: palette.figure,
              accent: accent,
              progress: progress,
            ),
          ),
        ),
      ),
    );
  }
}

class _SilhouettePainter extends CustomPainter {
  const _SilhouettePainter({
    required this.metric,
    required this.base,
    required this.accent,
    required this.progress,
  });

  final DashboardMetric metric;
  final Color base;
  final Color accent;
  final double progress;
  static const double _width = 112;
  static const double _height = 240;

  static final _body = Path()
    ..moveTo(56, 3)
    ..cubicTo(72, 3, 75, 23, 66, 36)
    ..quadraticBezierTo(63, 42, 67, 48)
    ..cubicTo(72, 53, 91, 55, 95, 70)
    ..cubicTo(99, 85, 98, 95, 103, 110)
    ..quadraticBezierTo(108, 124, 108, 139)
    ..cubicTo(108, 147, 101, 150, 98, 144)
    ..cubicTo(95, 138, 96, 130, 93, 124)
    ..quadraticBezierTo(86, 108, 82, 88)
    ..cubicTo(77, 96, 76, 109, 80, 123)
    ..cubicTo(85, 140, 83, 156, 79, 171)
    ..cubicTo(76, 183, 79, 194, 75, 209)
    ..quadraticBezierTo(72, 223, 77, 231)
    ..cubicTo(82, 241, 62, 242, 62, 234)
    ..cubicTo(59, 224, 65, 203, 60, 191)
    ..cubicTo(59, 183, 61, 177, 59, 167)
    ..quadraticBezierTo(56, 157, 56, 145)
    ..quadraticBezierTo(56, 157, 53, 167)
    ..cubicTo(51, 177, 53, 183, 52, 191)
    ..cubicTo(47, 203, 53, 224, 50, 234)
    ..cubicTo(50, 242, 30, 241, 35, 231)
    ..quadraticBezierTo(40, 223, 37, 209)
    ..cubicTo(33, 194, 36, 183, 33, 171)
    ..cubicTo(29, 156, 27, 140, 32, 123)
    ..cubicTo(36, 109, 35, 96, 30, 88)
    ..quadraticBezierTo(26, 108, 19, 124)
    ..cubicTo(16, 130, 17, 138, 14, 144)
    ..cubicTo(11, 150, 4, 147, 4, 139)
    ..quadraticBezierTo(4, 124, 9, 110)
    ..cubicTo(14, 95, 13, 85, 17, 70)
    ..cubicTo(21, 55, 40, 53, 45, 48)
    ..quadraticBezierTo(49, 42, 46, 36)
    ..cubicTo(37, 23, 40, 3, 56, 3)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / _width, size.height / _height);
    canvas.save();
    canvas.translate(
      (size.width - _width * scale) / 2,
      (size.height - _height * scale) / 2,
    );
    canvas.scale(scale);
    canvas.drawPath(_body, Paint()..color = base);
    canvas.clipPath(_body);
    final region = switch (metric) {
      DashboardMetric.hydration => Rect.fromLTRB(
        0,
        _height * (1 - progress.clamp(0.0, 1.0)),
        _width,
        _height,
      ),
      DashboardMetric.weight => null,
      DashboardMetric.steps => const Rect.fromLTRB(0, 156, _width, _height),
      DashboardMetric.workouts => const Rect.fromLTRB(31, 53, 81, 128),
    };
    if (region != null && !region.isEmpty) {
      canvas.drawRect(region, Paint()..color = accent);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SilhouettePainter oldDelegate) =>
      oldDelegate.metric != metric ||
      oldDelegate.base != base ||
      oldDelegate.accent != accent ||
      oldDelegate.progress != progress;
}
