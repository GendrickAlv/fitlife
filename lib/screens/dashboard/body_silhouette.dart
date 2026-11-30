import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../services/onboarding_service.dart';
import 'dashboard_reading.dart';

/// Silueta de proporciones fijas. Los datos se leen en el selector.
class BodySilhouette extends StatelessWidget {
  const BodySilhouette({
    super.key,
    required this.metric,
    this.fraction,
    this.style = SilhouetteStyle.neutral,
    this.size = const Size(124, 220),
  });

  final DashboardMetric metric;
  final double? fraction;
  final SilhouetteStyle style;
  final Size size;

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
            size: size,
            painter: _SilhouettePainter(
              metric: metric,
              style: style,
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
    required this.style,
    required this.base,
    required this.accent,
    required this.progress,
  });

  final DashboardMetric metric;
  final SilhouetteStyle style;
  final Color base;
  final Color accent;
  final double progress;
  static const double _width = 112;
  static const double _height = 240;

  static final _neutralBody = Path()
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

  static final _feminineBody = Path()
    ..moveTo(56, 3)
    ..cubicTo(71, 3, 74, 23, 65, 36)
    ..quadraticBezierTo(62, 42, 65, 48)
    ..cubicTo(70, 53, 86, 56, 90, 70)
    ..cubicTo(94, 85, 95, 95, 100, 110)
    ..quadraticBezierTo(105, 124, 105, 139)
    ..cubicTo(105, 147, 98, 150, 95, 144)
    ..cubicTo(92, 138, 93, 130, 90, 124)
    ..quadraticBezierTo(84, 108, 80, 88)
    ..cubicTo(73, 98, 72, 108, 78, 124)
    ..cubicTo(85, 141, 84, 156, 79, 171)
    ..cubicTo(76, 183, 78, 194, 74, 209)
    ..quadraticBezierTo(71, 223, 76, 231)
    ..cubicTo(81, 241, 62, 242, 62, 234)
    ..cubicTo(59, 224, 64, 203, 60, 191)
    ..cubicTo(59, 183, 61, 177, 59, 167)
    ..quadraticBezierTo(56, 157, 56, 145)
    ..quadraticBezierTo(56, 157, 53, 167)
    ..cubicTo(51, 177, 53, 183, 52, 191)
    ..cubicTo(48, 203, 53, 224, 50, 234)
    ..cubicTo(50, 242, 31, 241, 36, 231)
    ..quadraticBezierTo(41, 223, 38, 209)
    ..cubicTo(34, 194, 36, 183, 33, 171)
    ..cubicTo(28, 156, 27, 141, 34, 124)
    ..cubicTo(40, 108, 39, 98, 32, 88)
    ..quadraticBezierTo(28, 108, 22, 124)
    ..cubicTo(19, 130, 20, 138, 17, 144)
    ..cubicTo(14, 150, 7, 147, 7, 139)
    ..quadraticBezierTo(7, 124, 12, 110)
    ..cubicTo(17, 95, 18, 85, 22, 70)
    ..cubicTo(26, 56, 42, 53, 47, 48)
    ..quadraticBezierTo(50, 42, 47, 36)
    ..cubicTo(38, 23, 41, 3, 56, 3)
    ..close();

  static final _masculineBody = Path()
    ..moveTo(56, 3)
    ..cubicTo(73, 3, 76, 23, 67, 36)
    ..quadraticBezierTo(64, 42, 69, 48)
    ..cubicTo(76, 52, 96, 54, 100, 69)
    ..cubicTo(104, 84, 102, 95, 106, 110)
    ..quadraticBezierTo(110, 124, 110, 139)
    ..cubicTo(110, 147, 103, 150, 100, 144)
    ..cubicTo(97, 138, 98, 130, 95, 124)
    ..quadraticBezierTo(88, 108, 84, 88)
    ..cubicTo(81, 98, 80, 110, 81, 124)
    ..cubicTo(83, 140, 82, 156, 79, 171)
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
    ..cubicTo(30, 156, 29, 140, 31, 124)
    ..cubicTo(32, 110, 31, 98, 28, 88)
    ..quadraticBezierTo(24, 108, 17, 124)
    ..cubicTo(14, 130, 15, 138, 12, 144)
    ..cubicTo(9, 150, 2, 147, 2, 139)
    ..quadraticBezierTo(2, 124, 6, 110)
    ..cubicTo(10, 95, 8, 84, 12, 69)
    ..cubicTo(16, 54, 36, 52, 43, 48)
    ..quadraticBezierTo(48, 42, 45, 36)
    ..cubicTo(36, 23, 39, 3, 56, 3)
    ..close();

  Path get _path => switch (style) {
    SilhouetteStyle.neutral => _neutralBody,
    SilhouetteStyle.feminine => _feminineBody,
    SilhouetteStyle.masculine => _masculineBody,
  };

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / _width, size.height / _height);
    canvas.save();
    canvas.translate(
      (size.width - _width * scale) / 2,
      (size.height - _height * scale) / 2,
    );
    canvas.scale(scale);
    final body = _path;
    canvas.drawPath(body, Paint()..color = base);
    canvas.clipPath(body);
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
      oldDelegate.style != style ||
      oldDelegate.base != base ||
      oldDelegate.accent != accent ||
      oldDelegate.progress != progress;
}
