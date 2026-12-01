import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/weight_unit.dart';
import '../../data/models/water_entry.dart';
import '../../features/wellness/wellness.dart';
import '../../providers/activity_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/hydration_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/step_provider.dart';
import '../../providers/weight_provider.dart';
import '../../providers/weight_unit_provider.dart';
import '../../services/onboarding_service.dart';
import '../../widgets/app_snack.dart';
import '../../widgets/fit_life_layout.dart';
import '../../widgets/section_header.dart';
import '../history/activity_form_screen.dart';
import '../hydration/water_form_sheet.dart';
import '../routines/routines_screen.dart';
import '../weight/weight_form_screen.dart';
import 'body_silhouette.dart';
import 'dashboard_journal.dart';
import 'dashboard_metrics.dart';
import 'dashboard_reading.dart';
import 'metric_selector.dart';
import 'week_strip.dart';

/// Resumen diario. Consultar una fecha o métrica no escribe datos.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.isActive = true,
    this.onOpenTraining,
    this.clock,
  });

  final bool isActive;
  final VoidCallback? onOpenTraining;
  final DateTime Function()? clock;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with WidgetsBindingObserver {
  late DateTime _today;
  late DateTime _selectedDate;
  DashboardMetric _metric = DashboardMetric.hydration;
  Timer? _midnight;
  bool _addingWater = false;
  bool _waterNeedsReview = false;

  DateTime get _now => (widget.clock ?? DateTime.now)();
  bool get _isToday => DateUtilsX.isSameDay(_selectedDate, _today);

  SilhouetteStyle _silhouetteStyle(BuildContext context) {
    try {
      return context.watch<OnboardingService>().silhouetteStyle;
    } on ProviderNotFoundException {
      return SilhouetteStyle.neutral;
    }
  }

  @override
  void initState() {
    super.initState();
    _today = DateUtilsX.startOfDay(_now);
    _selectedDate = _today;
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnight();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _midnight?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _syncToday();
      _scheduleMidnight();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncToday();
      _scheduleMidnight();
    }
  }

  void _scheduleMidnight() {
    _midnight?.cancel();
    final now = _now;
    _midnight = Timer(DateUtilsX.endOfDayExclusive(now).difference(now), () {
      _syncToday();
      _scheduleMidnight();
    });
  }

  void _syncToday() {
    final nextDay = DateUtilsX.startOfDay(_now);
    if (nextDay == _today) return;
    setState(() {
      if (_isToday || _selectedDate.isAfter(nextDay)) _selectedDate = nextDay;
      _today = nextDay;
    });
  }

  Future<void> _pickDate() async {
    _syncToday();
    final day = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: _today,
    );
    if (mounted && day != null) setState(() => _selectedDate = day);
  }

  DateTime _entryDate() {
    final now = _now;
    return DateUtilsX.isSameDay(_selectedDate, now)
        ? now
        : DateTime(
            _selectedDate.year,
            _selectedDate.month,
            _selectedDate.day,
            now.hour,
            now.minute,
          );
  }

  Future<void> _reloadWater() async {
    if (_addingWater) return;
    final provider = context.read<HydrationProvider>();
    await provider.load();
    if (mounted && provider.error == null && _waterNeedsReview) {
      setState(() => _waterNeedsReview = false);
    }
  }

  Future<void> _refresh() async {
    _syncToday();
    final steps = context.read<StepProvider>();
    await Future.wait([
      context.read<ActivityProvider>().load(),
      context.read<WeightProvider>().load(),
      _reloadWater(),
      if (!steps.isTracking) steps.load(),
      context.read<ChallengeProvider>().load(),
      context.read<ProfileProvider>().load(),
    ]);
  }

  Future<void> _addWater() async {
    _syncToday();
    final provider = context.read<HydrationProvider>();
    if (!_isToday ||
        _addingWater ||
        _waterNeedsReview ||
        provider.isLoading ||
        provider.error != null) {
      return;
    }
    setState(() => _addingWater = true);
    await provider.add(WaterEntry(amountMl: 250, date: _entryDate()));
    if (!mounted) return;
    setState(() {
      _addingWater = false;
      _waterNeedsReview = provider.error != null;
    });
    if (!_waterNeedsReview) {
      AppSnack.success(context, '+250 ml de agua registrados');
    }
  }

  void _openTraining() {
    final openTab = widget.onOpenTraining;
    if (openTab != null) {
      openTab();
    } else {
      _open(const RoutinesScreen());
    }
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    if (DateUtilsX.startOfDay(_now) != _today) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncToday();
      });
    }
    final activities = context.watch<ActivityProvider>();
    final water = context.watch<HydrationProvider>();
    final weight = context.watch<WeightProvider>();
    final steps = context.watch<StepProvider>();
    final profile = context.watch<ProfileProvider>();
    final pref = profile.profile;
    final goalsKnown = !profile.isLoading && profile.error == null;
    final week = activities.activitiesInWeek(
      DateUtilsX.startOfWeek(_selectedDate),
    );
    final activeDays = {for (final item in week) DateUtilsX.dayKey(item.date)};
    final stepCount = steps.stepsInRange(
      _selectedDate,
      DateUtilsX.endOfDayExclusive(_selectedDate),
    );
    final (loading, error, retry, hasData, reading) = switch (_metric) {
      DashboardMetric.hydration => (
        water.isLoading,
        water.error,
        _reloadWater,
        water.entries.isNotEmpty,
        _goalReading(
          water.totalForDay(_selectedDate),
          goalsKnown ? pref.dailyWaterGoalMl : 0,
          Fmt.liters,
          label: _isToday || !goalsKnown ? null : 'Meta actual',
        ),
      ),
      DashboardMetric.weight => (
        weight.isLoading,
        weight.error,
        weight.load,
        weight.entries.isNotEmpty,
        _weightReading(
          weight,
          goalsKnown ? pref.goalWeightKg : null,
          WeightUnitProvider.watchOf(context),
        ),
      ),
      DashboardMetric.steps => (
        steps.isLoading,
        steps.error,
        steps.isTracking ? null : steps.load,
        stepCount > 0 || steps.history.isNotEmpty,
        _goalReading(
          stepCount,
          goalsKnown ? pref.dailyStepGoal : 0,
          Fmt.integer,
          unit: 'pasos',
          label: _isToday || !goalsKnown
              ? 'Pasos registrados'
              : 'Pasos registrados · meta actual',
        ),
      ),
      DashboardMetric.workouts => (
        activities.isLoading,
        activities.error,
        activities.load,
        activities.activities.isNotEmpty,
        _goalReading(
          week.length,
          goalsKnown ? pref.weeklyWorkoutGoal : 0,
          Fmt.integer,
          unit: 'sesiones',
          label: _isToday || !goalsKnown
              ? 'Sesiones de la semana'
              : 'Sesiones de la semana · meta actual',
        ),
      ),
    };
    final visible = loading && !hasData
        ? const DashboardReading('Cargando…')
        : error != null && !hasData
        ? const DashboardReading('Sin datos disponibles')
        : reading;
    final theme = Theme.of(context);
    final wellnessTip = WellnessCatalog.featuredTipForDate(clock: _today);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: PageWidth(
          maxWidth: 560,
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FitLifeMark(),
                      ),
                    ),
                    Flexible(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () =>
                              Navigator.of(context)
                                  .pushNamed(AppRoutes.settings),
                          child: const Text(
                            'Perfil y ajustes',
                            textAlign: TextAlign.end,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Semantics(
                  header: true,
                  child: Text(
                    dashboardGreeting(_now.hour, pref.name),
                    style: theme.textTheme.headlineMedium,
                  ),
                ),
                Text(
                  DateFormat.MMMMEEEEd('es').format(_selectedDate),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                WeekStrip(
                  today: _today,
                  selected: _selectedDate,
                  activeDays: activeDays,
                  onSelected: (date) => setState(() => _selectedDate = date),
                  onPickDate: _pickDate,
                ),
                if (!_isToday)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => setState(() => _selectedDate = _today),
                      child: const Text('Volver a hoy'),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Center(
                    child: BodySilhouette(
                      metric: _metric,
                      fraction: visible.fraction,
                      style: _silhouetteStyle(context),
                    ),
                  ),
                ),
                MetricSelector(
                  selected: _metric,
                  reading: visible,
                  onSelected: (metric) => setState(() => _metric = metric),
                ),
                if (visible.detail case final detail?)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      detail,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                if (error != null ||
                    (_metric == DashboardMetric.hydration && _waterNeedsReview))
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: LoadNotice(
                      message:
                          _metric == DashboardMetric.hydration &&
                              _waterNeedsReview
                          ? 'No se pudo confirmar la actualización. Revisa el registro antes de volver a guardar.'
                          : 'No se pudo actualizar la métrica. Se muestran los datos disponibles.',
                      onRetry: loading ? null : retry,
                    ),
                  ),
                if (profile.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: LoadNotice(
                      message: 'No se pudieron comprobar las metas del perfil.',
                      onRetry: profile.isLoading ? null : profile.load,
                    ),
                  ),
                const SizedBox(height: 8),
                _actions(water),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () =>
                      _open(ActivityFormScreen(initialDate: _entryDate())),
                  icon: const Icon(Icons.add),
                  label: const Text('Registrar actividad'),
                ),
                const SizedBox(height: 24),
                DashboardJournal(date: _selectedDate),
                if (wellnessTip != null) ...[
                  SectionHeader(
                    title: 'Bienestar',
                    actionLabel: 'Ver todos',
                    onAction: () =>
                        _open(WellnessCatalogScreen(currentDate: _today)),
                  ),
                  FeaturedWellnessCard(
                    tip: wellnessTip,
                    onTap: () =>
                        _open(WellnessTipDetailScreen(tip: wellnessTip)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  DashboardReading _weightReading(
    WeightProvider provider,
    double? goal,
    WeightUnit unit,
  ) {
    final entry = latestWeightThrough(provider.entries, _selectedDate);
    final detail = [
      if (entry != null) 'Medido el ${Fmt.date(entry.date)}',
      if (goal != null && goal.isFinite && goal > 0)
        'Meta actual: ${WeightUnits.formatWeight(goal, unit)}',
    ].join(' · ');
    return DashboardReading(
      entry == null
          ? 'Sin registro'
          : WeightUnits.formatWeight(entry.weightKg, unit),
      detail: detail.isEmpty ? null : detail,
    );
  }

  DashboardReading _goalReading(
    int amount,
    int goal,
    String Function(int) format, {
    String? label,
    String? unit,
  }) {
    final value = format(amount);
    return DashboardReading(
      (goal > 0 ? '$value / ${format(goal)}' : value) +
          (unit == null ? '' : ' $unit'),
      detail: label,
      fraction: goalFraction(amount, goal),
    );
  }

  Widget _actions(HydrationProvider water) {
    final actions = switch (_metric) {
      DashboardMetric.hydration => [
        if (_isToday)
          OutlinedButton(
            key: const ValueKey('home-quick-water'),
            onPressed:
                _addingWater ||
                    _waterNeedsReview ||
                    water.isLoading ||
                    water.error != null
                ? null
                : _addWater,
            child: Text(_addingWater ? 'Guardando…' : '+250 ml'),
          ),
        TextButton(
          onPressed: _addingWater || _waterNeedsReview
              ? null
              : () => WaterFormSheet.show(context, initialDate: _entryDate()),
          child: Text(
            _isToday
                ? 'Otra cantidad'
                : 'Registrar para ${Fmt.shortDay(_selectedDate)}',
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.hydration),
          child: const Text('Ver agua'),
        ),
      ],
      DashboardMetric.weight => [
        OutlinedButton(
          onPressed: () => _open(WeightFormScreen(initialDate: _entryDate())),
          child: const Text('Registrar peso'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.weight),
          child: const Text('Ver peso'),
        ),
      ],
      DashboardMetric.steps => [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.steps),
          child: Text(_isToday ? 'Ver pasos' : 'Ver sensor de hoy'),
        ),
      ],
      DashboardMetric.workouts => [
        OutlinedButton(
          onPressed: _openTraining,
          child: const Text('Ver rutinas'),
        ),
      ],
    };
    return Wrap(spacing: 8, runSpacing: 4, children: actions);
  }
}
