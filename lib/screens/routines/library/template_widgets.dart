import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/training_facets.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/catalog_exercise.dart';
import '../../../data/models/routine.dart';
import '../../../providers/exercise_catalog_provider.dart';
import '../../../widgets/fit_life_layout.dart';
import '../routine_form_screen.dart';
import 'exercise_detail_screen.dart';

/// Fila de plantilla: nombre y datos que ayudan a elegir.
class TemplateRow extends StatelessWidget {
  const TemplateRow({super.key, required this.template});

  final RoutineTemplate template;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = template;
    final equipment = t.equipment.every(TrainingFacets.noEquipment.contains)
        ? 'Sin equipo'
        : t.equipment
              .where((e) => !TrainingFacets.noEquipment.contains(e))
              .map((e) => TrainingFacets.label(TrainingFacets.equipment, e))
              .join(', ');
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.only(left: 4),
          title: Text(t.name, style: theme.textTheme.titleMedium),
          subtitle: Text(
            '${Fmt.plural(t.exercises.length, 'ejercicio', 'ejercicios')} · '
            '${t.estimatedMinutes} min · $equipment',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => TemplateDetailScreen(template: t),
            ),
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}

/// Detalle de una plantilla. «Usar como rutina» abre el formulario con una
/// copia independiente; nada se guarda hasta confirmar.
class TemplateDetailScreen extends StatelessWidget {
  const TemplateDetailScreen({super.key, required this.template});

  final RoutineTemplate template;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catalog = context.watch<ExerciseCatalogProvider>();
    final t = template;
    return Scaffold(
      appBar: AppBar(title: const Text('Rutina de ejemplo')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: catalog.catalog == null
                ? null
                : () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          RoutineFormScreen(draft: t.toDraft(catalog.catalog!)),
                    ),
                  ),
            icon: const Icon(Icons.copy_all_outlined),
            label: const Text('Usar como rutina'),
          ),
        ),
      ),
      body: PageWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Semantics(
              header: true,
              child: Text(t.name, style: theme.textTheme.headlineSmall),
            ),
            const SizedBox(height: 4),
            Text(
              '${TrainingFacets.label(TrainingFacets.modalities, t.modality)} · '
              '${TrainingFacets.label(TrainingFacets.difficulties, t.difficulty)} · '
              '${t.estimatedMinutes} min aprox.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (t.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(t.description, style: theme.textTheme.bodyLarge),
            ],
            const SizedBox(height: 8),
            Text(
              'Es un ejemplo editable: al usarla se crea una copia propia que '
              'puedes ajustar antes de guardar.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Semantics(
              header: true,
              child: Text(
                'Ejercicios (${t.exercises.length})',
                style: theme.textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 4),
            for (final te in t.exercises)
              _TemplateExerciseRow(
                entry: te,
                exercise: catalog.byId(te.exerciseId),
              ),
          ],
        ),
      ),
    );
  }
}

class _TemplateExerciseRow extends StatelessWidget {
  const _TemplateExerciseRow({required this.entry, required this.exercise});

  final TemplateExercise entry;
  final CatalogExercise? exercise;

  @override
  Widget build(BuildContext context) {
    final e = exercise;
    final value = switch (e?.tracking) {
      ExerciseTracking.duration => '${entry.sets} x ${entry.seconds} s',
      ExerciseTracking.distance =>
        '${entry.sets} x ${Fmt.decimal(entry.distanceKm ?? 0, maxDecimals: 2)} km',
      _ => '${entry.sets} x ${entry.reps}',
    };
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(e?.name ?? entry.exerciseId),
          subtitle: Text(
            entry.restSeconds == null
                ? value
                : '$value · descanso ${entry.restSeconds} s',
          ),
          trailing: e == null ? null : const Icon(Icons.chevron_right),
          onTap: e == null
              ? null
              : () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ExerciseDetailScreen(exercise: e),
                  ),
                ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}
