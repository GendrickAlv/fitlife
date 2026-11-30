import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

/// Categorías temáticas del módulo educativo de bienestar (RF-11).
enum WellnessCategory {
  hydration,
  training,
  rest,
  recovery,
  mobility,
  dailyActivity,
}

/// Etiquetas, iconos y roles cromáticos accesibles para [WellnessCategory].
extension WellnessCategoryX on WellnessCategory {
  /// Nombre visible en español.
  String get label => switch (this) {
    WellnessCategory.hydration => 'Hidratación',
    WellnessCategory.training => 'Entrenamiento',
    WellnessCategory.rest => 'Descanso',
    WellnessCategory.recovery => 'Recuperación',
    WellnessCategory.mobility => 'Movilidad',
    WellnessCategory.dailyActivity => 'Actividad diaria',
  };

  /// Icono Material coherente con la familia usada en FitLife.
  IconData get icon => switch (this) {
    WellnessCategory.hydration => Icons.water_drop_outlined,
    WellnessCategory.training => Icons.fitness_center,
    WellnessCategory.rest => Icons.bedtime_outlined,
    WellnessCategory.recovery => Icons.spa_outlined,
    WellnessCategory.mobility => Icons.accessibility_new,
    WellnessCategory.dailyActivity => Icons.directions_walk,
  };

  /// Color de acento adaptado al tema activo.
  Color accentColor(BuildContext context) {
    final colors = AppColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return switch (this) {
      WellnessCategory.hydration => colors.water.accent,
      WellnessCategory.training => colors.training.accent,
      WellnessCategory.rest => colors.weight.accent,
      WellnessCategory.recovery => colors.steps.accent,
      WellnessCategory.mobility => Color(dark ? 0xFFD7BBEB : 0xFF6B4C80),
      WellnessCategory.dailyActivity => Theme.of(context).colorScheme.primary,
    };
  }

  /// Superficie suave asociada al acento en tema claro u oscuro.
  Color surfaceColor(BuildContext context) {
    final colors = AppColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return switch (this) {
      WellnessCategory.hydration => colors.water.surface,
      WellnessCategory.training => colors.training.surface,
      WellnessCategory.rest => colors.weight.surface,
      WellnessCategory.recovery => colors.steps.surface,
      WellnessCategory.mobility => Color(dark ? 0xFF33293A : 0xFFF1EBF5),
      WellnessCategory.dailyActivity => Theme.of(
        context,
      ).colorScheme.primaryContainer,
    };
  }
}
