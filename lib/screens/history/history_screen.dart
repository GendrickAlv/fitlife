import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/mutation_result.dart';
import '../../core/constants.dart';
import '../../core/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/activity.dart';
import '../../providers/activity_provider.dart';
import '../../widgets/app_snack.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/fit_life_layout.dart';
import '../routines/filter_chip_bar.dart';
import 'activity_form_screen.dart';

enum HistoryPeriod {
  week('Semana'),
  month('Mes'),
  all('Todo');

  const HistoryPeriod(this.label);
  final String label;
}

/// Registro de actividades, con acceso a los listados de peso y agua.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  HistoryPeriod _period = HistoryPeriod.week;
  String? _category;
  final _pendingDeletes = <int>{};

  void _openForm([Activity? activity]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ActivityFormScreen(activity: activity),
      ),
    );
  }

  List<Activity> _filter(List<Activity> all) {
    final now = DateTime.now();
    final from = switch (_period) {
      HistoryPeriod.week => DateUtilsX.startOfWeek(now),
      HistoryPeriod.month => DateTime(now.year, now.month),
      HistoryPeriod.all => null,
    };
    final end = DateUtilsX.endOfDayExclusive(now);
    return all
        .where(
          (activity) =>
              (_category == null || activity.category == _category) &&
              (from == null ||
                  (!activity.date.isBefore(from) &&
                      activity.date.isBefore(end))),
        )
        .toList();
  }

  Future<void> _delete(Activity activity, {bool confirm = false}) async {
    final id = activity.id;
    if (id == null || _pendingDeletes.contains(id)) return;
    if (confirm) {
      final confirmed = await ConfirmDialog.show(
        context,
        'Eliminar actividad',
        '¿Eliminar «${activity.title}» del registro?',
      );
      if (!mounted || !confirmed || _pendingDeletes.contains(id)) return;
    }
    final provider = context.read<ActivityProvider>();
    _pendingDeletes.add(id);
    final result = await provider.delete(id);
    _pendingDeletes.remove(id);
    if (!mounted) return;
    if (result != MutationResult.saved) {
      AppSnack.error(
        context,
        provider.error ??
            'No se pudo confirmar el cambio. Recarga el registro.',
      );
      return;
    }
    AppSnack.action(
      context,
      'Actividad eliminada',
      label: 'Deshacer',
      onPressed: () => provider.add(activity),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ActivityProvider>();
    final all = provider.activities;
    final items = _filter(all);
    final rows = _buildRows(items);
    return Scaffold(
      appBar: AppBar(title: const Text('Registro')),
      body: PageWidth(
        child: ListView.builder(
          key: const PageStorageKey('activity-history'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: rows.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) return _header(provider, items, all.isEmpty);
            final item = rows[index - 1];
            if (item is DateTime) return _DayHeader(day: item);
            final entry = item as Activity;
            return _ActivityTile(
              key: ValueKey('activity-${entry.id}'),
              activity: entry,
              onTap: () => _openForm(entry),
              onDismiss: () => _delete(entry),
              onDelete: () => _delete(entry, confirm: true),
            );
          },
        ),
      ),
    );
  }

  Widget _header(
    ActivityProvider provider,
    List<Activity> items,
    bool noActivities,
  ) {
    final theme = Theme.of(context);
    final editingFilter = _category != null || _period != HistoryPeriod.week;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              selected: true,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Text('Actividad', style: theme.textTheme.titleMedium),
                ),
              ),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.weight),
              child: const Text('Peso'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.hydration),
              child: const Text('Agua'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _openForm,
          icon: const Icon(Icons.add),
          label: const Text('Registrar actividad'),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            for (final period in HistoryPeriod.values)
              ChoiceChip(
                label: Text(period.label),
                selected: _period == period,
                onSelected: (_) => setState(() => _period = period),
              ),
          ],
        ),
        FilterChipBar(
          chips: [
            FilterChipSpec(
              label: 'Todas',
              selected: _category == null,
              onTap: () => setState(() => _category = null),
            ),
            for (final category in RoutineCategory.all)
              FilterChipSpec(
                label: category,
                selected: _category == category,
                onTap: () => setState(
                  () => _category = _category == category ? null : category,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (provider.error != null)
          LoadNotice(
            message: 'No se pudo actualizar el historial.',
            onRetry: provider.load,
          )
        else if (provider.isLoading && noActivities)
          const LoadingNotice(label: 'Cargando actividades')
        else if (noActivities)
          const EmptyState(
            icon: Icons.history,
            title: 'Sin actividades',
            message: 'Tus actividades registradas aparecerán aquí.',
          )
        else if (items.isEmpty)
          EmptyState(
            icon: Icons.filter_alt_off_outlined,
            title: 'Sin resultados',
            message: 'No hay actividades con estos filtros.',
            actionLabel: editingFilter ? 'Limpiar filtros' : 'Ver todas',
            onAction: () => setState(() {
              _period = HistoryPeriod.all;
              _category = null;
            }),
          )
        else
          _ActivityTotals(activities: items),
      ],
    );
  }

  List<Object> _buildRows(List<Activity> items) {
    final rows = <Object>[];
    DateTime? current;
    for (final activity in items) {
      final day = DateUtilsX.startOfDay(activity.date);
      if (current != day) {
        rows.add(day);
        current = day;
      }
      rows.add(activity);
    }
    return rows;
  }
}

class _ActivityTotals extends StatelessWidget {
  const _ActivityTotals({required this.activities});

  final List<Activity> activities;

  @override
  Widget build(BuildContext context) {
    final minutes = activities.fold<int>(
      0,
      (sum, a) => sum + a.durationMinutes,
    );
    final calories = activities.fold<int>(0, (sum, a) => sum + a.calories);
    final colors = AppColors.of(context).training;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            Text(Fmt.plural(activities.length, 'sesión', 'sesiones')),
            Text('${Fmt.integer(minutes)} min'),
            Text('${Fmt.integer(calories)} kcal estimadas'),
          ],
        ),
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day});
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final today = DateUtilsX.startOfDay(DateTime.now());
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final label = day == today
        ? 'Hoy'
        : day == yesterday
        ? 'Ayer'
        : DateFormat.MMMMEEEEd('es').format(day);
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Semantics(
        header: true,
        child: Text(label, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    super.key,
    required this.activity,
    required this.onTap,
    required this.onDismiss,
    required this.onDelete,
  });

  final Activity activity;
  final VoidCallback onTap;
  final Future<void> Function() onDismiss;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dismissible(
      key: ValueKey('dismiss-${activity.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        await onDismiss();
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        color: theme.colorScheme.errorContainer,
        child: Icon(
          Icons.delete_outline,
          color: theme.colorScheme.onErrorContainer,
        ),
      ),
      child: Column(
        children: [
          ListTile(
            onTap: onTap,
            contentPadding: const EdgeInsets.only(left: 4),
            leading: Icon(
              CategoryStyle.icon(activity.category),
              color: theme.colorScheme.onSurfaceVariant,
            ),
            title: Text(activity.title),
            subtitle: Text(
              '${Fmt.integer(activity.durationMinutes)} min · ${Fmt.integer(activity.calories)} kcal estimadas',
            ),
            trailing: PopupMenuButton<bool>(
              tooltip: 'Opciones de ${activity.title}',
              onSelected: (edit) => edit ? onTap() : onDelete(),
              itemBuilder: (_) => const [
                PopupMenuItem(value: true, child: Text('Editar')),
                PopupMenuItem(value: false, child: Text('Eliminar')),
              ],
            ),
          ),
          const Divider(height: 1),
        ],
      ),
    );
  }
}
