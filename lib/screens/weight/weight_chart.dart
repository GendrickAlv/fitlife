import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/weight_unit.dart';
import '../../data/models/weight_entry.dart';

/// Gráfico de mediciones registradas con una referencia opcional.
class WeightChart extends StatelessWidget {
  /// Crea el gráfico. [entries] debe estar en orden cronológico ascendente.
  const WeightChart({
    super.key,
    required this.entries,
    this.goalKg,
    this.unit = WeightUnit.kg,
  });

  /// Registros (más antiguo primero).
  final List<WeightEntry> entries;

  /// Peso objetivo para la línea punteada (en kg canónicos).
  final double? goalKg;

  /// Unidad de visualización.
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final showLabels = MediaQuery.textScalerOf(context).scale(12) <= 16;
    final goalDisplay = goalKg == null
        ? null
        : WeightUnits.kgToDisplay(goalKg!, unit);
    final values = [
      for (final e in entries) WeightUnits.kgToDisplay(e.weightKg, unit),
      ?goalDisplay,
    ];
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final pad = math.max(1.0, (hi - lo) * 0.2);
    final minY = (lo - pad).floorToDouble();
    final maxY = (hi + pad).ceilToDouble();
    final interval = math.max(1.0, ((maxY - minY) / 4).ceilToDouble());
    final last = entries.length - 1;
    final dayFmt = DateFormat('d MMM', 'es');
    final labelStep = math.max(1, (entries.length / 4).ceil());

    return AspectRatio(
      aspectRatio: 1.6,
      child: LineChart(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 150),
        LineChartData(
          minX: entries.length == 1 ? -1 : 0,
          maxX: entries.length == 1 ? 1 : last.toDouble(),
          minY: minY,
          maxY: maxY,
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: interval,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: scheme.outlineVariant, strokeWidth: 0.6),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: showLabels,
                reservedSize: 44,
                interval: interval,
                getTitlesWidget: (v, meta) {
                  // Solo marcas regulares: evita que min/max (p. ej. 79) se
                  // peguen a la marca de intervalo contigua (80).
                  final ratio = v / interval;
                  if ((ratio - ratio.roundToDouble()).abs() > 1e-6) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      Fmt.decimal(v, maxDecimals: 0),
                      style: theme.textTheme.labelSmall,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: showLabels,
                reservedSize: 36,
                interval: 1,
                getTitlesWidget: (v, meta) {
                  final i = v.round();
                  final show =
                      (v - i).abs() < 0.01 &&
                      i >= 0 &&
                      i <= last &&
                      (i % labelStep == 0 || i == last);
                  if (!show) return const SizedBox.shrink();
                  return SideTitleWidget(
                    meta: meta,
                    fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                    child: Text(
                      dayFmt.format(entries[i].date),
                      style: theme.textTheme.labelSmall,
                    ),
                  );
                },
              ),
            ),
          ),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              if (goalDisplay != null)
                HorizontalLine(
                  y: goalDisplay,
                  color: scheme.tertiary,
                  strokeWidth: 1.5,
                  dashArray: const [6, 4],
                  label: HorizontalLineLabel(
                    show: showLabels,
                    alignment: Alignment.topRight,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.tertiary,
                    ),
                    labelResolver: (_) => 'Meta',
                  ),
                ),
            ],
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => scheme.inverseSurface,
              getTooltipItems: (spots) => [
                for (final s in spots)
                  LineTooltipItem(
                    '${Fmt.date(entries[s.x.round()].date)}\n'
                    '${WeightUnits.formatDisplayValue(s.y, unit)}',
                    TextStyle(
                      color: scheme.onInverseSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (var i = 0; i < entries.length; i++)
                  FlSpot(
                    i.toDouble(),
                    WeightUnits.kgToDisplay(entries[i].weightKg, unit),
                  ),
              ],
              color: AppColors.of(context).weight.accent,
              barWidth: 3,
              dotData: FlDotData(show: entries.length <= 15),
            ),
          ],
        ),
      ),
    );
  }
}
