import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

enum DashboardMetric { hydration, weight, steps, workouts }

extension DashboardMetricLabel on DashboardMetric {
  String get label => switch (this) {
    DashboardMetric.hydration => 'Hidratación',
    DashboardMetric.weight => 'Peso',
    DashboardMetric.steps => 'Pasos',
    DashboardMetric.workouts => 'Entrenamiento',
  };

  IconData get icon => switch (this) {
    DashboardMetric.hydration => Icons.water_drop_outlined,
    DashboardMetric.weight => Icons.monitor_weight_outlined,
    DashboardMetric.steps => Icons.directions_walk,
    DashboardMetric.workouts => Icons.fitness_center,
  };

  MetricColors colors(BuildContext context) {
    final palette = AppColors.of(context);
    return switch (this) {
      DashboardMetric.hydration => palette.water,
      DashboardMetric.weight => palette.weight,
      DashboardMetric.steps => palette.steps,
      DashboardMetric.workouts => palette.training,
    };
  }
}

class DashboardReading {
  const DashboardReading(this.value, {this.detail, this.fraction});

  final String value;
  final String? detail;
  final double? fraction;
}
