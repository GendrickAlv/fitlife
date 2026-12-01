import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/weight_unit.dart';
import '../../data/models/weight_entry.dart';

/// Última medición y cambios en lenguaje neutral.
class WeightSummaryCard extends StatelessWidget {
  const WeightSummaryCard({
    super.key,
    required this.latest,
    required this.change,
    required this.bmi,
    required this.goalKg,
    this.unit = WeightUnit.kg,
  });

  final WeightEntry latest;
  final double? change;
  final double? bmi;
  final double? goalKg;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final difference = change;
    final currentGoal = goalKg;
    final bodyMassIndex = bmi;
    return Card(
      color: AppColors.of(context).weight.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Peso actual', style: text.titleMedium),
            const SizedBox(height: 4),
            Text(
              WeightUnits.formatWeight(latest.weightKg, unit),
              style: text.displaySmall,
            ),
            Text(Fmt.date(latest.date)),
            const SizedBox(height: 8),
            if (difference == null)
              const Text('Se necesitan más registros para ver un cambio.')
            else
              Text(
                'Cambio desde el primer registro · ${signedWeight(difference, unit: unit)}',
              ),
            if (currentGoal != null && currentGoal.isFinite && currentGoal > 0)
              Text(
                'Meta personal · ${WeightUnits.formatWeight(currentGoal, unit)}',
              ),
            if (bodyMassIndex != null && bodyMassIndex.isFinite) ...[
              const SizedBox(height: 8),
              Text(
                'IMC · ${Fmt.decimal(bodyMassIndex)}',
                style: text.titleMedium,
              ),
              const Text('Indicador general calculado con peso y estatura.'),
            ],
          ],
        ),
      ),
    );
  }
}

String signedWeight(double delta, {WeightUnit unit = WeightUnit.kg}) =>
    WeightUnits.formatSignedDelta(delta, unit);
