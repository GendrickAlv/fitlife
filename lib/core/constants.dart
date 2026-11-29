import 'package:material_ui/material_ui.dart';

/// Categorías de rutina disponibles.
class RoutineCategory {
  const RoutineCategory._();

  /// Todas las categorías.
  static const all = <String>[
    'Fuerza',
    'Cardio',
    'HIIT',
    'Flexibilidad',
    'Yoga',
    'Deporte',
    'Otro',
  ];
}

/// Niveles de dificultad de una rutina.
class Difficulty {
  const Difficulty._();

  /// Todos los niveles.
  static const all = <String>['Principiante', 'Intermedio', 'Avanzado'];
}

/// Tipos de desafío semanal.
enum ChallengeType { workouts, minutes, calories, water, steps }

/// Metadatos de presentación de [ChallengeType].
extension ChallengeTypeX on ChallengeType {
  /// Nombre en español.
  String get label => switch (this) {
    ChallengeType.workouts => 'Entrenamientos',
    ChallengeType.minutes => 'Minutos activos',
    ChallengeType.calories => 'Calorías quemadas',
    ChallengeType.water => 'Agua',
    ChallengeType.steps => 'Pasos',
  };

  /// Unidad del objetivo.
  String get unit => switch (this) {
    ChallengeType.workouts => 'sesiones',
    ChallengeType.minutes => 'min',
    ChallengeType.calories => 'kcal',
    ChallengeType.water => 'L',
    ChallengeType.steps => 'pasos',
  };

  /// Icono representativo.
  IconData get icon => switch (this) {
    ChallengeType.workouts => Icons.fitness_center,
    ChallengeType.minutes => Icons.timer_outlined,
    ChallengeType.calories => Icons.local_fire_department_outlined,
    ChallengeType.water => Icons.water_drop_outlined,
    ChallengeType.steps => Icons.directions_walk,
  };
}

/// Icono y color asociados a cada categoría.
class CategoryStyle {
  const CategoryStyle._();

  /// Icono de la [category].
  static IconData icon(String category) => switch (category) {
    'Fuerza' => Icons.fitness_center,
    'Cardio' => Icons.directions_run,
    'HIIT' => Icons.bolt,
    'Flexibilidad' => Icons.accessibility_new,
    'Yoga' => Icons.self_improvement,
    'Deporte' => Icons.sports_soccer,
    _ => Icons.sports_gymnastics,
  };

  /// Paleta cualitativa de categorías. El nombre acompaña siempre al color.
  static Color color(BuildContext context, String category) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return switch (category) {
      'Fuerza' => Color(dark ? 0xFFE5B58F : 0xFF8A5132),
      'Cardio' => Color(dark ? 0xFF8FC9E7 : 0xFF246B92),
      'HIIT' => Color(dark ? 0xFFF0AAC3 : 0xFF88425B),
      'Flexibilidad' => Color(dark ? 0xFFD7BBEB : 0xFF735386),
      'Yoga' => Color(dark ? 0xFF9BCBBF : 0xFF3B6960),
      'Deporte' => Color(dark ? 0xFFD7CF9F : 0xFF6E602D),
      _ => Color(dark ? 0xFFCAD1D8 : 0xFF515B65),
    };
  }
}

/// Metas por defecto.
class Defaults {
  const Defaults._();

  static const dailyWaterGoalMl = 2500;
  static const dailyStepGoal = 8000;
  static const weeklyWorkoutGoal = 4;
  static const heightCm = 170.0;
  static const profileName = 'Atleta';
  static const waterQuickAmountsMl = <int>[150, 250, 330, 500];
}
