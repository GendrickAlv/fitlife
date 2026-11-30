import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Cabecera de marca con formas geométricas planas y transición limpia al contenido.
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    super.key,
    required this.child,
    this.stepLabel,
    this.onBack,
  });

  final Widget child;
  final String? stepLabel;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final headerBg = dark ? const Color(0xFF18241F) : AppColors.brandForest;
    final shapePrimary = dark
        ? const Color(0xFF23382F)
        : const Color(0xFF2B6856);
    final shapeSecondary = dark
        ? const Color(0xFF2E493D)
        : const Color(0xFF397D68);
    return Scaffold(
      backgroundColor: headerBg,
      body: Column(
        children: [
          ClipRect(
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _HeaderShapesPainter(
                      primary: shapePrimary,
                      secondary: shapeSecondary,
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            if (onBack != null)
                              IconButton(
                                tooltip: 'Atrás',
                                onPressed: onBack,
                                color: Colors.white,
                                icon: const Icon(Icons.arrow_back),
                              )
                            else
                              const SizedBox(height: 48),
                            const Spacer(),
                            if (stepLabel != null)
                              Text(
                                stepLabel!,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Center(
                          child: Image.asset(
                            'assets/branding/fitlife_logo_horizontal_dark.png',
                            height: 44,
                            fit: BoxFit.contain,
                            semanticLabel: 'FitLife',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderShapesPainter extends CustomPainter {
  const _HeaderShapesPainter({required this.primary, required this.secondary});

  final Color primary;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      Offset(size.width * 0.14, size.height * 0.25),
      size.height * 0.55,
      Paint()..color = primary,
    );
    canvas.drawCircle(
      Offset(size.width * 0.86, size.height * 0.18),
      size.height * 0.48,
      Paint()..color = secondary,
    );
    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.85),
      size.height * 0.34,
      Paint()..color = primary,
    );
  }

  @override
  bool shouldRepaint(_HeaderShapesPainter old) =>
      old.primary != primary || old.secondary != secondary;
}
