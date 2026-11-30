import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/formatters.dart';
import '../../providers/profile_provider.dart';
import '../../providers/step_provider.dart';
import '../../widgets/app_snack.dart';
import '../../widgets/chart_values.dart';
import '../../widgets/fit_life_layout.dart';

/// Pasos por acelerómetro y entrada manual en el mismo registro diario.
class StepCounterScreen extends StatelessWidget {
  const StepCounterScreen({super.key});

  Future<void> _addManual(BuildContext context) async {
    final provider = context.read<StepProvider>();
    final count = await showDialog<int>(
      context: context,
      builder: (_) => _ManualStepsDialog(autoCounting: provider.isTracking),
    );
    if (count == null || !context.mounted) return;
    final saved = await provider.addManualSteps(count);
    if (!context.mounted) return;
    if (!saved) {
      AppSnack.error(
        context,
        'No se pudieron guardar los pasos. No se agregó ningún paso; puedes intentarlo de nuevo.',
      );
      return;
    }
    AppSnack.success(
      context,
      Fmt.plural(count, 'paso agregado', 'pasos agregados'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StepProvider>();
    final profile = context.watch<ProfileProvider>();
    final theme = Theme.of(context);
    final palette = AppColors.of(context).steps;
    final goal = profile.error == null && !profile.isLoading
        ? profile.profile.dailyStepGoal
        : 0;
    final days = DateUtilsX.lastDays(7);
    final values = [
      for (final day in days)
        provider.stepsInRange(day, DateUtilsX.endOfDayExclusive(day)),
    ];
    final today = values.last;
    final progress = goal > 0 ? (today / goal).clamp(0.0, 1.0) : null;
    final cm = profile.profile.heightCm;
    final stride = cm.isFinite && cm > 0 ? cm * 0.415 / 100 : 0.762;
    return Scaffold(
      appBar: AppBar(title: const Text('Sensor de pasos')),
      body: PageWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (provider.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: LoadNotice(
                  message: 'No se pudieron actualizar los pasos.',
                  onRetry: provider.isTracking || provider.isLoading
                      ? null
                      : provider.load,
                ),
              ),
            Card(
              color: palette.surface,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pasos registrados hoy',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      provider.isLoading
                          ? 'Cargando…'
                          : provider.error != null && provider.history.isEmpty
                          ? 'Sin datos disponibles'
                          : Fmt.integer(today),
                      style: theme.textTheme.displaySmall,
                    ),
                    if (progress != null && provider.error == null) ...[
                      Text('Meta actual · ${Fmt.integer(goal)} pasos'),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: progress,
                        color: palette.accent,
                        backgroundColor: theme.colorScheme.surface,
                        minHeight: 6,
                      ),
                    ],
                    const SizedBox(height: 8),
                    const Text(
                      'Estimación con acelerómetro y pasos agregados a mano.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (!provider.isSupported)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'Este dispositivo no tiene acelerómetro disponible. Puedes registrar tus pasos manualmente.',
                ),
              ),
            if (provider.isTracking)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Semantics(
                  liveRegion: true,
                  child: const Text('Contando pasos...'),
                ),
              ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (provider.isSupported)
                  FilledButton(
                    onPressed: provider.isTracking
                        ? provider.stop
                        : provider.start,
                    child: Text(
                      provider.isTracking ? 'Detener conteo' : 'Iniciar conteo',
                    ),
                  ),
                OutlinedButton(
                  onPressed: () => _addManual(context),
                  child: const Text('Agregar pasos'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (provider.error == null && !provider.isLoading) ...[
              Text(
                '${Fmt.decimal(today * stride / 1000, maxDecimals: 2)} km estimados · '
                '${Fmt.integer(today * 0.04)} kcal estimadas',
              ),
              const SizedBox(height: 24),
              Semantics(
                header: true,
                child: Text(
                  'Últimos 7 días',
                  style: theme.textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 8),
              _StepsChart(days: days, values: values, goal: goal),
              ChartValues(
                values: [
                  for (final (index, date) in days.indexed)
                    (
                      label: Fmt.date(date),
                      value: '${Fmt.integer(values[index])} pasos',
                    ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            const ExpansionTile(
              title: Text('Cómo se cuentan los pasos'),
              tilePadding: EdgeInsets.zero,
              children: [
                Text(
                  'El conteo automático detecta picos de aceleración con la aplicación activa. La posición del dispositivo puede afectar la estimación.\n\n'
                  'Cada paso se asigna al día en que ocurre, también si cruzas la medianoche. Si cierras la aplicación o el sistema la detiene, el conteo se interrumpe y se conservan los pasos ya guardados.\n\n'
                  'Los pasos agregados a mano se suman a los del sensor. Agrega solo los que el sensor no contó.',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StepsChart extends StatelessWidget {
  const _StepsChart({
    required this.days,
    required this.values,
    required this.goal,
  });

  final List<DateTime> days;
  final List<int> values;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = AppColors.of(context).steps;
    final maxValue = [1, goal, ...values].reduce((a, b) => a > b ? a : b);
    final showLabels = MediaQuery.textScalerOf(context).scale(13) <= 19;
    return SizedBox(
      height: 170,
      child: BarChart(
        BarChartData(
          maxY: maxValue * 1.2,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(enabled: false),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              if (goal > 0)
                HorizontalLine(
                  y: goal.toDouble(),
                  color: scheme.outline,
                  dashArray: [5, 4],
                ),
            ],
          ),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(),
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: showLabels,
                reservedSize: 26,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= days.length) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      Fmt.weekdayInitial(days[index]),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (final (index, value) in values.indexed)
              BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: value.toDouble(),
                    width: 16,
                    color: colors.accent,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ],
              ),
          ],
        ),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 150),
      ),
    );
  }
}

/// Diálogo para agregar pasos manualmente (1 a 50.000).
class _ManualStepsDialog extends StatefulWidget {
  const _ManualStepsDialog({required this.autoCounting});

  /// Con el conteo automático activo se avisa para no sumar los mismos pasos.
  final bool autoCounting;

  @override
  State<_ManualStepsDialog> createState() => _ManualStepsDialogState();
}

class _ManualStepsDialogState extends State<_ManualStepsDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validate(String? v) {
    if (v == null || v.trim().isEmpty) return 'Introduce un número';
    final n = int.tryParse(v.trim());
    if (n == null) return 'Introduce un número entero';
    if (n < 1 || n > 50000) return 'Debe estar entre 1 y 50.000';
    return null;
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(int.parse(_controller.text.trim()));
    } else {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Agregar pasos'),
      content: Form(
        key: _formKey,
        autovalidateMode: _autovalidate,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.autoCounting) ...[
              const Text(
                'El conteo automático está activo. Agrega solo los pasos que no se hayan contado.',
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Pasos',
                suffixText: 'pasos',
                border: OutlineInputBorder(),
              ),
              validator: _validate,
              onFieldSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Agregar')),
      ],
    );
  }
}
