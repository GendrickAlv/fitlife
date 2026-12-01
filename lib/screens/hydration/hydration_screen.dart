import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/mutation_result.dart';
import '../../core/constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/water_entry.dart';
import '../../providers/hydration_provider.dart';
import '../../providers/profile_provider.dart';
import '../../widgets/app_snack.dart';
import '../../widgets/chart_values.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/fit_life_layout.dart';
import 'hydration_chart.dart';
import 'water_form_sheet.dart';

/// Hidratación diaria, acciones rápidas y consulta de tomas.
class HydrationScreen extends StatefulWidget {
  const HydrationScreen({super.key});

  @override
  State<HydrationScreen> createState() => _HydrationScreenState();
}

class _HydrationScreenState extends State<HydrationScreen> {
  bool _showAll = false;
  bool _adding = false;
  final _pendingDeletes = <int>{};

  Future<void> _add(int ml) async {
    final provider = context.read<HydrationProvider>();
    if (_adding || provider.isLoading || provider.error != null) return;
    setState(() => _adding = true);
    await provider.add(WaterEntry(amountMl: ml, date: DateTime.now()));
    if (!mounted) return;
    setState(() => _adding = false);
    if (provider.error == null) {
      AppSnack.success(context, '+${Fmt.ml(ml)} registrados');
    }
  }

  Future<void> _delete(WaterEntry entry, {bool confirm = false}) async {
    final id = entry.id;
    if (id == null || _pendingDeletes.contains(id)) return;
    if (confirm) {
      final ok = await ConfirmDialog.show(
        context,
        'Eliminar registro',
        '¿Eliminar ${Fmt.ml(entry.amountMl)}?',
      );
      if (!mounted || !ok || _pendingDeletes.contains(id)) return;
    }
    final provider = context.read<HydrationProvider>();
    _pendingDeletes.add(id);
    final result = await provider.delete(id);
    _pendingDeletes.remove(id);
    if (!mounted) return;
    if (result != MutationResult.saved) {
      AppSnack.error(
        context,
        provider.error ?? 'No se pudo confirmar el cambio. Recarga el agua.',
      );
      return;
    }
    AppSnack.action(
      context,
      'Registro eliminado',
      label: 'Deshacer',
      onPressed: () => provider.add(entry),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HydrationProvider>();
    final profile = context.watch<ProfileProvider>();
    final goal = profile.error == null && !profile.isLoading
        ? profile.profile.dailyWaterGoalMl
        : 0;
    final items = _showAll ? provider.entries : provider.todayEntries;
    final loading = provider.isLoading && provider.entries.isEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Hidratación')),
      body: PageWidth(
        child: ListView.builder(
          key: const PageStorageKey('water-entries'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: items.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return _overview(provider, goal, loading, items.isEmpty);
            }
            final item = items[index - 1];
            return _WaterRow(
              entry: item,
              showDate: _showAll,
              key: ValueKey(item.id),
              onEdit: () => WaterFormSheet.show(context, entry: item),
              onDelete: () => _delete(item, confirm: true),
              onDismiss: () => _delete(item),
            );
          },
        ),
      ),
    );
  }

  Widget _overview(
    HydrationProvider provider,
    int goal,
    bool loading,
    bool empty,
  ) {
    final theme = Theme.of(context);
    final water = AppColors.of(context).water;
    final totals = provider.dailyTotals(7);
    final canShowTotals =
        !loading && (provider.error == null || provider.entries.isNotEmpty);
    final percent = goal > 0 ? provider.todayTotalMl / goal : null;
    final entryEnabled =
        !_adding && !provider.isLoading && provider.error == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (provider.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: LoadNotice(
              message: 'No se pudo actualizar el agua. Recarga y revisa las tomas antes de volver a guardar.',
              onRetry: provider.isLoading ? null : provider.load,
            ),
          )
        else if (loading)
          const LoadingNotice(label: 'Cargando hidratación'),
        if (canShowTotals)
          Card(
            color: water.surface,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Agua registrada hoy',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Fmt.liters(provider.todayTotalMl),
                    style: theme.textTheme.displaySmall,
                  ),
                  if (percent != null) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Text('Meta actual · ${Fmt.liters(goal)}'),
                        Text('${(percent * 100).round()}%'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: percent.clamp(0.0, 1.0),
                      color: water.accent,
                      backgroundColor: theme.colorScheme.surface,
                      minHeight: 6,
                    ),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final ml in Defaults.waterQuickAmountsMl)
              OutlinedButton(
                onPressed: entryEnabled ? () => _add(ml) : null,
                child: Text('+${Fmt.ml(ml)}'),
              ),
            FilledButton.tonal(
              onPressed: entryEnabled
                  ? () => WaterFormSheet.show(context)
                  : null,
              child: const Text('Personalizado'),
            ),
          ],
        ),
        if (_adding)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Semantics(liveRegion: true, child: const Text('Guardando…')),
          ),
        if (canShowTotals) ...[
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text('Últimos 7 días', style: theme.textTheme.titleLarge),
          ),
          Text(
            'Promedio · ${Fmt.liters(totals.values.reduce((a, b) => a + b) ~/ totals.length)}',
          ),
          const SizedBox(height: 12),
          HydrationWeekChart(totals: totals, goalMl: goal),
          ChartValues(
            values: [
              for (final item in totals.entries)
                (label: Fmt.date(item.key), value: Fmt.ml(item.value)),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              header: true,
              child: Text(
                _showAll ? 'Historial de tomas' : 'Registros de hoy',
                style: theme.textTheme.titleLarge,
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _showAll = !_showAll),
              child: Text(_showAll ? 'Solo hoy' : 'Ver todos'),
            ),
          ],
        ),
        if (empty && !loading && provider.error == null)
          EmptyState(
            icon: Icons.water_drop_outlined,
            title: _showAll ? 'Sin tomas registradas' : 'Aún no has bebido hoy',
            message: 'Las tomas que registres aparecen aquí.',
          ),
      ],
    );
  }
}

class _WaterRow extends StatelessWidget {
  const _WaterRow({
    super.key,
    required this.entry,
    required this.showDate,
    required this.onEdit,
    required this.onDelete,
    required this.onDismiss,
  });

  final WaterEntry entry;
  final bool showDate;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Future<void> Function() onDismiss;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final time = TimeOfDay.fromDateTime(entry.date).format(context);
    return Dismissible(
      key: ValueKey('dismiss-${entry.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        await onDismiss();
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: scheme.errorContainer,
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: onEdit,
            title: Text(Fmt.ml(entry.amountMl)),
            subtitle: Text(showDate ? '${Fmt.date(entry.date)} · $time' : time),
            trailing: PopupMenuButton<bool>(
              tooltip: 'Opciones de la toma',
              onSelected: (edit) => edit ? onEdit() : onDelete(),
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
