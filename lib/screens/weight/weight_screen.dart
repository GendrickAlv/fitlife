import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/mutation_result.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/weight_unit.dart';
import '../../data/models/weight_entry.dart';
import '../../providers/profile_provider.dart';
import '../../providers/weight_provider.dart';
import '../../providers/weight_unit_provider.dart';
import '../../widgets/app_snack.dart';
import '../../widgets/chart_values.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/fit_life_layout.dart';
import 'weight_chart.dart';
import 'weight_form_screen.dart';
import 'weight_summary_card.dart';

/// Última medición, evolución e historial editable.
class WeightScreen extends StatefulWidget {
  const WeightScreen({super.key});

  @override
  State<WeightScreen> createState() => _WeightScreenState();
}

class _WeightScreenState extends State<WeightScreen> {
  final _pendingDeletes = <int>{};

  void _openForm([WeightEntry? entry]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => WeightFormScreen(entry: entry)),
    );
  }

  Future<void> _delete(WeightEntry entry, {bool confirm = false}) async {
    final id = entry.id;
    if (id == null || _pendingDeletes.contains(id)) return;
    if (confirm) {
      final ok = await ConfirmDialog.show(
        context,
        'Eliminar registro',
        '¿Eliminar la medición del ${Fmt.date(entry.date)}?',
      );
      if (!mounted || !ok || _pendingDeletes.contains(id)) return;
    }
    final provider = context.read<WeightProvider>();
    _pendingDeletes.add(id);
    final result = await provider.delete(id);
    _pendingDeletes.remove(id);
    if (!mounted) return;
    if (result != MutationResult.saved) {
      AppSnack.error(
        context,
        provider.error ?? 'No se pudo confirmar el cambio. Recarga el peso.',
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
    final provider = context.watch<WeightProvider>();
    final profile = context.watch<ProfileProvider>();
    final unit = WeightUnitProvider.watchOf(context);
    final goal = profile.profile.goalWeightKg;
    final validGoal =
        !profile.isLoading &&
            profile.error == null &&
            goal != null &&
            goal.isFinite &&
            goal > 0
        ? goal
        : null;
    final entries = provider.entries;
    return Scaffold(
      appBar: AppBar(title: const Text('Peso')),
      body: PageWidth(
        child: ListView.builder(
          key: const PageStorageKey('weight-entries'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: entries.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return _overview(
                provider,
                profile.profile.heightCm,
                validGoal,
                unit,
              );
            }
            final entry = entries[index - 1];
            final previous = index < entries.length ? entries[index] : null;
            return _WeightRow(
              key: ValueKey(entry.id),
              entry: entry,
              unit: unit,
              delta: previous == null
                  ? null
                  : entry.weightKg - previous.weightKg,
              onEdit: () => _openForm(entry),
              onDelete: () => _delete(entry, confirm: true),
              onDismiss: () => _delete(entry),
            );
          },
        ),
      ),
    );
  }

  Widget _overview(
    WeightProvider provider,
    double height,
    double? goal,
    WeightUnit unit,
  ) {
    final entries = provider.entries;
    final latest = provider.latest;
    final text = Theme.of(context).textTheme;
    final recent = entries
        .where((e) => e.weightKg.isFinite)
        .take(30)
        .toList()
        .reversed
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (provider.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: LoadNotice(
              message: 'No se pudo actualizar el peso. Recarga para comprobar tus registros.',
              onRetry: provider.isLoading ? null : provider.load,
            ),
          )
        else if (provider.isLoading && entries.isEmpty)
          const LoadingNotice(label: 'Cargando registros de peso')
        else if (latest == null)
          const EmptyState(
            icon: Icons.monitor_weight_outlined,
            title: 'Sin registros de peso',
            message: 'Puedes guardar una medición con su fecha y unidad.',
          ),
        if (latest != null) ...[
          WeightSummaryCard(
            latest: latest,
            change: provider.changeSinceFirst,
            bmi: provider.bmi(height),
            goalKg: goal,
            unit: unit,
          ),
          const SizedBox(height: 12),
        ],
        FilledButton.icon(
          onPressed: provider.isLoading ? null : _openForm,
          icon: const Icon(Icons.add),
          label: const Text('Registrar peso'),
        ),
        if (recent.length > 1) ...[
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text('Evolución', style: text.titleLarge),
          ),
          Text(
            'Mediciones en ${unit.symbol} · ${Fmt.date(recent.first.date)} a ${Fmt.date(recent.last.date)}',
          ),
          const SizedBox(height: 12),
          WeightChart(entries: recent, goalKg: goal, unit: unit),
          ChartValues(
            values: [
              for (final e in recent)
                (
                  label: Fmt.dateTime(e.date),
                  value: WeightUnits.formatWeight(e.weightKg, unit),
                ),
            ],
          ),
        ],
        if (entries.isNotEmpty) ...[
          const SizedBox(height: 20),
          Semantics(
            header: true,
            child: Text('Historial', style: text.titleLarge),
          ),
        ],
      ],
    );
  }
}

class _WeightRow extends StatelessWidget {
  const _WeightRow({
    super.key,
    required this.entry,
    required this.unit,
    required this.delta,
    required this.onEdit,
    required this.onDelete,
    required this.onDismiss,
  });

  final WeightEntry entry;
  final WeightUnit unit;
  final double? delta;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Future<void> Function() onDismiss;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final difference = delta;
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
            title: Text(WeightUnits.formatWeight(entry.weightKg, unit)),
            subtitle: Text(
              [
                Fmt.date(entry.date),
                if (difference != null && difference.isFinite)
                  signedWeight(difference, unit: unit),
                if (entry.note.isNotEmpty) entry.note,
              ].join(' · '),
            ),
            trailing: PopupMenuButton<bool>(
              tooltip: 'Opciones de la medición',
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
