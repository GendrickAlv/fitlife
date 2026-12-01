import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/routine.dart';
import '../../providers/routine_provider.dart';
import '../../providers/weight_unit_provider.dart';
import '../../widgets/app_snack.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/fit_life_layout.dart';
import '../history/activity_form_screen.dart';
import 'routine_form_screen.dart';
import '../../providers/exercise_catalog_provider.dart';
import 'library/exercise_detail_screen.dart';

/// Rutina guardada y acceso al registro de un entrenamiento realizado.
class RoutineDetailScreen extends StatelessWidget {
  const RoutineDetailScreen({super.key, required this.routine});

  final Routine routine;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RoutineProvider>();
    final id = routine.id;
    final current = id == null ? routine : provider.byId(id) ?? routine;
    final theme = Theme.of(context);
    final color = AppColors.of(context).training;
    return Scaffold(
      appBar: AppBar(title: const Text('Rutina')),
      body: PageWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Card(
              color: color.surface,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        current.name,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('${current.category} · ${current.difficulty}'),
                    Text('${Fmt.integer(current.durationMinutes)} min'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ActivityFormScreen(fromRoutine: current),
                ),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Registrar entrenamiento'),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton(
                  onPressed: id == null
                      ? null
                      : () => provider.toggleFavorite(id),
                  child: Text(
                    current.isFavorite
                        ? 'Quitar de favoritas'
                        : 'Marcar favorita',
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RoutineFormScreen(routine: current),
                    ),
                  ),
                  child: const Text('Editar rutina'),
                ),
                TextButton(
                  onPressed: id == null
                      ? null
                      : () => _delete(context, current),
                  child: const Text('Eliminar rutina'),
                ),
              ],
            ),
            if (provider.error != null)
              LoadNotice(
                message: 'No se pudo actualizar la rutina.',
                onRetry: provider.load,
              ),
            if (current.description.trim().isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(current.description),
            ],
            const SizedBox(height: 20),
            Semantics(
              header: true,
              child: Text(
                'Ejercicios (${current.exercises.length})',
                style: theme.textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 8),
            for (final exercise in current.exercises) ...[
              Builder(
                builder: (context) {
                  final id = exercise.catalogExerciseId;
                  final entry = id == null
                      ? null
                      : context.watch<ExerciseCatalogProvider>().byId(id);
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      exercise.name,
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      exerciseSummary(
                        exercise,
                        unit: WeightUnitProvider.watchOf(context),
                      ),
                    ),
                    trailing: entry == null
                        ? null
                        : const Icon(Icons.chevron_right),
                    onTap: entry == null
                        ? null
                        : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ExerciseDetailScreen(exercise: entry),
                            ),
                          ),
                  );
                },
              ),
              const Divider(height: 1),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, Routine routine) async {
    final id = routine.id;
    if (id == null) return;
    final ok = await ConfirmDialog.show(
      context,
      'Eliminar rutina',
      '¿Eliminar «${routine.name}»? Las actividades realizadas se conservarán.',
    );
    if (!ok || !context.mounted) return;
    final provider = context.read<RoutineProvider>();
    await provider.delete(id);
    if (!context.mounted) return;
    if (provider.error != null) {
      AppSnack.error(
        context,
        'No se pudo confirmar el cambio. Recarga las rutinas.',
      );
      return;
    }
    AppSnack.success(context, 'Rutina eliminada');
    Navigator.of(context).pop();
  }
}
