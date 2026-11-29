import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants.dart';
import '../../../core/utils/formatters.dart';
import 'chart_card.dart';

/// Distribución de sesiones con cifras visibles por categoría.
class CategoryPieChart extends StatelessWidget {
  const CategoryPieChart({super.key, required this.counts});

  final List<MapEntry<String, int>> counts;

  @override
  Widget build(BuildContext context) {
    final total = counts.fold(0, (sum, item) => sum + item.value);
    if (total == 0) {
      return const ChartCard(
        title: 'Sesiones por categoría',
        child: ChartEmpty(
          message: 'Sin sesiones en este periodo',
          icon: Icons.pie_chart_outline,
        ),
      );
    }
    final text = Theme.of(context).textTheme;
    return ChartCard(
      title: 'Sesiones por categoría',
      height: 144,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in counts)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 2,
                children: [
                  Text(item.key, style: text.bodyMedium),
                  Text(
                    '${Fmt.plural(item.value, 'sesión', 'sesiones')} · ${(item.value * 100 / total).round()}%',
                    style: text.labelMedium,
                  ),
                ],
              ),
            ),
        ],
      ),
      child: ExcludeSemantics(
        child: PieChart(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 150),
          PieChartData(
            sectionsSpace: counts.length == 1 ? 0 : 2,
            centerSpaceRadius: 42,
            pieTouchData: PieTouchData(enabled: false),
            sections: [
              for (final item in counts)
                PieChartSectionData(
                  value: item.value.toDouble(),
                  color: CategoryStyle.color(context, item.key),
                  radius: 18,
                  showTitle: false,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
