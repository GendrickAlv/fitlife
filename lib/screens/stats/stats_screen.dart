import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/weight_unit.dart';
import '../../providers/activity_provider.dart';
import '../../providers/hydration_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/weight_provider.dart';
import '../../providers/weight_unit_provider.dart';
import '../../widgets/chart_values.dart';
import '../../widgets/fit_life_layout.dart';
import 'stats_metrics.dart';
import 'widgets/activity_minutes_chart.dart';
import 'widgets/category_pie_chart.dart';
import 'widgets/hydration_bar_chart.dart';
import 'widgets/summary_tiles.dart';
import 'widgets/weight_line_chart.dart';

/// Evolución por período con datos de cada gráfico disponibles como texto.
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  int _period = 7;

  @override
  Widget build(BuildContext context) {
    final days = DateUtilsX.lastDays(_period);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Progreso'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Actividad'),
              Tab(text: 'Peso'),
              Tab(text: 'Hidratación'),
            ],
          ),
        ),
        body: PageWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    for (final period in [7, 30])
                      ChoiceChip(
                        label: Text('$period días'),
                        selected: _period == period,
                        onSelected: (_) => setState(() => _period = period),
                      ),
                    TextButton(
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.challenges),
                      child: const Text('Ver retos'),
                    ),
                    TextButton(
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.steps),
                      child: const Text('Ver pasos'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _ActivityTab(days: days),
                    _WeightTab(days: days),
                    _HydrationTab(days: days),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _tabPadding = EdgeInsets.fromLTRB(16, 8, 16, 24);

class _ActivityTab extends StatelessWidget {
  const _ActivityTab({required this.days});

  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ActivityProvider>();
    final inPeriod = activitiesInPeriod(provider.activities, days);
    final minutesMap = provider.minutesPerDay(days.length);
    final minutes = [for (final day in days) minutesMap[day] ?? 0];
    final totalMin = minutes.fold(0, (sum, value) => sum + value);
    return ListView(
      key: const PageStorageKey('stats-activity'),
      padding: _tabPadding,
      children: [
        if (provider.error != null)
          LoadNotice(
            message: 'No se pudieron actualizar las actividades.',
            onRetry: provider.load,
          )
        else if (provider.isLoading && provider.activities.isEmpty)
          const LoadingNotice(label: 'Cargando estadísticas de actividad'),
        if ((!provider.isLoading && provider.error == null) ||
            provider.activities.isNotEmpty) ...[
          if (inPeriod.isNotEmpty) ...[
            SummaryTiles(
              items: [
                SummaryItem('Sesiones', Fmt.integer(inPeriod.length)),
                SummaryItem('Minutos', Fmt.integer(totalMin)),
                SummaryItem(
                  'Min por sesión',
                  Fmt.integer(totalMin / inPeriod.length),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          ActivityMinutesChart(days: days, minutes: minutes),
          if (inPeriod.isNotEmpty)
            ChartValues(
              label: 'Ver minutos por fecha',
              values: [
                for (final (index, date) in days.indexed)
                  (
                    label: Fmt.date(date),
                    value: '${Fmt.integer(minutes[index])} min',
                  ),
              ],
            ),
          const SizedBox(height: 12),
          CategoryPieChart(counts: sessionsByCategory(inPeriod)),
        ],
      ],
    );
  }
}

class _WeightTab extends StatelessWidget {
  const _WeightTab({required this.days});

  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeightProvider>();
    final pref = context.watch<ProfileProvider>();
    final unit = WeightUnitProvider.watchOf(context);
    final target = pref.profile.goalWeightKg;
    final goal =
        !pref.isLoading &&
            pref.error == null &&
            target != null &&
            target.isFinite &&
            target > 0
        ? target
        : null;
    final perDay = <DateTime, double>{};
    for (final entry in provider.entries) {
      if (entry.weightKg.isFinite && entry.weightKg > 0) {
        perDay.putIfAbsent(
          DateUtilsX.startOfDay(entry.date),
          () => entry.weightKg,
        );
      }
    }
    final weights = [for (final day in days) perDay[day]];
    final values = weights.whereType<double>().toList();
    return ListView(
      key: const PageStorageKey('stats-weight'),
      padding: _tabPadding,
      children: [
        if (provider.error != null)
          LoadNotice(
            message: 'No se pudieron actualizar las mediciones.',
            onRetry: provider.load,
          )
        else if (provider.isLoading && provider.entries.isEmpty)
          const LoadingNotice(label: 'Cargando estadísticas de peso'),
        if ((!provider.isLoading && provider.error == null) ||
            provider.entries.isNotEmpty) ...[
          if (values.isNotEmpty) ...[
            SummaryTiles(
              items: [
                SummaryItem(
                  'Mínimo',
                  WeightUnits.formatWeight(
                    values.reduce((a, b) => a < b ? a : b),
                    unit,
                  ),
                ),
                SummaryItem(
                  'Máximo',
                  WeightUnits.formatWeight(
                    values.reduce((a, b) => a > b ? a : b),
                    unit,
                  ),
                ),
                SummaryItem(
                  'Promedio',
                  WeightUnits.formatWeight(
                    values.reduce((a, b) => a + b) / values.length,
                    unit,
                  ),
                ),
                if (goal != null)
                  SummaryItem(
                    'Meta personal',
                    WeightUnits.formatWeight(goal, unit),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          WeightLineChart(
            days: days,
            weights: weights,
            goalKg: goal,
            unit: unit,
          ),
          if (values.isNotEmpty)
            ChartValues(
              label: 'Ver mediciones por fecha',
              values: [
                for (final (index, date) in days.indexed)
                  (
                    label: Fmt.date(date),
                    value: weights[index] == null
                        ? 'Sin medición'
                        : WeightUnits.formatWeight(weights[index]!, unit),
                  ),
              ],
            ),
        ],
      ],
    );
  }
}

class _HydrationTab extends StatelessWidget {
  const _HydrationTab({required this.days});

  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HydrationProvider>();
    final pref = context.watch<ProfileProvider>();
    final goal = !pref.isLoading && pref.error == null
        ? pref.profile.dailyWaterGoalMl
        : 0;
    final totals = [for (final day in days) provider.totalForDay(day)];
    final avg = totals.fold(0, (sum, value) => sum + value) / days.length;
    final reached = totals.where((value) => value >= goal).length;
    return ListView(
      key: const PageStorageKey('stats-hydration'),
      padding: _tabPadding,
      children: [
        if (provider.error != null)
          LoadNotice(
            message: 'No se pudo actualizar la hidratación.',
            onRetry: provider.load,
          )
        else if (provider.isLoading && provider.entries.isEmpty)
          const LoadingNotice(label: 'Cargando estadísticas de hidratación'),
        if ((!provider.isLoading && provider.error == null) ||
            provider.entries.isNotEmpty) ...[
          SummaryTiles(
            items: [
              SummaryItem('Promedio diario', Fmt.ml(avg.round())),
              if (goal > 0)
                SummaryItem(
                  'Días con meta',
                  '${(reached * 100 / days.length).round()}%',
                ),
            ],
          ),
          const SizedBox(height: 12),
          HydrationBarChart(days: days, totalsMl: totals, goalMl: goal),
          if (totals.any((value) => value > 0))
            ChartValues(
              label: 'Ver agua por fecha',
              values: [
                for (final (index, date) in days.indexed)
                  (label: Fmt.date(date), value: Fmt.ml(totals[index])),
              ],
            ),
        ],
      ],
    );
  }
}
