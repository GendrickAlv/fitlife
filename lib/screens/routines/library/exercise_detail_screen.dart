import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/training_facets.dart';
import '../../../data/models/catalog_exercise.dart';
import '../../../data/models/routine.dart';
import '../../../providers/routine_provider.dart';
import '../../../widgets/fit_life_layout.dart';
import '../routine_form_screen.dart';
import 'exercise_demo.dart';

/// Ficha de un ejercicio de la biblioteca.
///
/// En modo selección ([selected] no es null) la acción principal añade o
/// quita el ejercicio de la selección y devuelve el nuevo estado con `pop`.
/// En modo exploración ofrece «Añadir a rutina», que abre el formulario sin
/// guardar nada hasta que el usuario confirme.
class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({
    super.key,
    required this.exercise,
    this.selected,
  });

  final CatalogExercise exercise;

  /// Estado en la selección actual; null fuera del modo selección.
  final bool? selected;

  /// Músculos que la vista frontal no muestra (están en la cara posterior).
  static const hiddenInFront = {
    'lats',
    'upper_back',
    'lower_back',
    'posterior_deltoid',
    'triceps',
    'glutes',
    'hamstrings',
    'calves',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final e = exercise;
    final selectionMode = selected != null;
    return Scaffold(
      appBar: AppBar(title: const Text('Ejercicio')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: selectionMode
              ? FilledButton.icon(
                  onPressed: () => Navigator.of(context).pop(!selected!),
                  icon: Icon(selected! ? Icons.remove : Icons.add),
                  label: Text(
                    selected!
                        ? 'Quitar de la selección'
                        : 'Añadir a la selección',
                  ),
                )
              : FilledButton.icon(
                  onPressed: () => _addToRoutine(context),
                  icon: const Icon(Icons.playlist_add),
                  label: const Text('Añadir a rutina'),
                ),
        ),
      ),
      body: PageWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Semantics(
              header: true,
              child: Text(e.name, style: theme.textTheme.headlineSmall),
            ),
            const SizedBox(height: 4),
            Text(
              _facts(e),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            ExerciseDemo(exercise: e),
            const SizedBox(height: 20),
            _Muscles(exercise: e),
            const SizedBox(height: 20),
            _Section(
              title: 'Cómo se hace',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < e.instructions.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 28,
                            child: Text(
                              '${i + 1}.',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              e.instructions[i],
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (e.commonMistakes.isNotEmpty)
              Theme(
                data: theme.copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(
                    'Errores frecuentes',
                    style: theme.textTheme.titleMedium,
                  ),
                  children: [
                    for (final m in e.commonMistakes)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.remove),
                        minLeadingWidth: 20,
                        title: Text(m),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            _Section(
              title: 'Datos',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Fact(
                    'Equipo',
                    e.equipment
                        .map(
                          (x) =>
                              TrainingFacets.label(TrainingFacets.equipment, x),
                        )
                        .join(', '),
                  ),
                  _Fact(
                    'Dónde',
                    e.locations
                        .map(
                          (x) =>
                              TrainingFacets.label(TrainingFacets.locations, x),
                        )
                        .join(', '),
                  ),
                  _Fact('Se registra por', switch (e.tracking) {
                    ExerciseTracking.repetitions => 'Repeticiones',
                    ExerciseTracking.duration => 'Tiempo',
                    ExerciseTracking.distance => 'Distancia',
                  }),
                  _Fact('Sugerencia editable', _suggestion(e)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Contenido orientativo en revisión por el equipo. '
              'No sustituye la indicación de un profesional.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _facts(CatalogExercise e) {
    final parts = <String>[
      e.modalities
          .map((m) => TrainingFacets.label(TrainingFacets.modalities, m))
          .join(' y '),
      TrainingFacets.label(TrainingFacets.difficulties, e.difficulty),
    ];
    return parts.join(' · ');
  }

  static String _suggestion(CatalogExercise e) {
    final s = e.suggested;
    final main = switch (e.tracking) {
      ExerciseTracking.repetitions =>
        '${s.sets} series de ${s.reps} repeticiones',
      ExerciseTracking.duration => '${s.sets} series de ${s.seconds} s',
      ExerciseTracking.distance =>
        '${s.sets} × ${s.distanceKm.toString().replaceAll('.', ',')} km',
    };
    return s.restSeconds == null ? main : '$main, descanso ${s.restSeconds} s';
  }

  Future<void> _addToRoutine(BuildContext context) async {
    final routines = context.read<RoutineProvider>().routines;
    final choice = await showModalBottomSheet<Object>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Añadir «${exercise.name}»',
                style: Theme.of(sheet).textTheme.titleLarge,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Nueva rutina'),
              onTap: () => Navigator.of(sheet).pop('new'),
            ),
            if (routines.isNotEmpty) const Divider(),
            for (final r in routines)
              ListTile(
                title: Text(r.name),
                subtitle: Text('${r.exercises.length} ejercicios'),
                onTap: () => Navigator.of(sheet).pop(r),
              ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    final entry = exercise.toRoutineExercise();
    final Widget form;
    if (choice is Routine) {
      form = RoutineFormScreen(
        routine: choice.copyWith(exercises: [...choice.exercises, entry]),
      );
    } else {
      form = RoutineFormScreen(
        draft: Routine(
          name: '',
          category:
              TrainingFacets.routineCategoryFor[exercise.modalities.first] ??
              'Otro',
          difficulty:
              TrainingFacets.routineDifficultyFor[exercise.difficulty] ??
              'Principiante',
          durationMinutes: 0,
          estimatedCalories: 0,
          exercises: [entry],
          createdAt: DateTime.now(),
        ),
      );
    }
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => form));
  }
}

class _Muscles extends StatelessWidget {
  const _Muscles({required this.exercise});

  final CatalogExercise exercise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final e = exercise;
    String names(List<String> ids) => ids
        .map((m) => TrainingFacets.label(TrainingFacets.muscles, m))
        .join(', ');
    if (e.primaryMuscles.isEmpty && e.secondaryMuscles.isEmpty) {
      return _Section(
        title: 'Zonas que trabaja',
        child: Text(
          e.bodyRegions.isEmpty
              ? 'Sin zona específica.'
              : e.bodyRegions
                    .map(
                      (r) =>
                          TrainingFacets.label(TrainingFacets.bodyRegions, r),
                    )
                    .join(', '),
          style: theme.textTheme.bodyLarge,
        ),
      );
    }
    final hidden = e.media?.view == 'front'
        ? [
            ...e.primaryMuscles,
            ...e.secondaryMuscles,
          ].where(ExerciseDetailScreen.hiddenInFront.contains).toList()
        : const <String>[];
    return _Section(
      title: 'Músculos trabajados',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (e.primaryMuscles.isNotEmpty)
            _LegendRow(
              kind: _Swatch.primary,
              label: 'Principal',
              value: names(e.primaryMuscles),
            ),
          if (e.secondaryMuscles.isNotEmpty)
            _LegendRow(
              kind: _Swatch.secondary,
              label: 'Secundarios',
              value: names(e.secondaryMuscles),
            ),
          if (hidden.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'La vista frontal no muestra: ${names(hidden)}.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Zonas orientativas de participación, no una medición.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _Swatch { primary, secondary }

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.kind,
    required this.label,
    required this.value,
  });

  final _Swatch kind;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3, right: 12),
            child: ExcludeSemantics(
              child: CustomPaint(
                size: const Size(28, 16),
                painter: _SwatchPainter(kind),
              ),
            ),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: value),
                ],
              ),
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

/// Muestra de leyenda con los mismos colores que las ilustraciones (fondo
/// claro del clip, terracota sólido para el principal y rayado para los
/// secundarios), en ambos temas. No depende solo del color.
class _SwatchPainter extends CustomPainter {
  _SwatchPainter(this.kind);

  final _Swatch kind;

  static const _clipBackground = Color(0xFFF6F8F4);
  static const _primary = Color(0xFF8A5132);
  static const _secondaryFill = Color(0xFFEBCDB8);
  static const _stripe = Color(0xFFA8663F);

  @override
  void paint(Canvas canvas, Size size) {
    final outer = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(8),
    );
    canvas.drawRRect(outer, Paint()..color = _clipBackground);
    final inner = outer.deflate(3);
    if (kind == _Swatch.primary) {
      canvas.drawRRect(inner, Paint()..color = _primary);
      return;
    }
    canvas.save();
    canvas.clipRRect(inner);
    canvas.drawRRect(inner, Paint()..color = _secondaryFill);
    final stripe = Paint()
      ..color = _stripe
      ..strokeWidth = 2.6;
    for (double x = -size.height; x < size.width; x += 7) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        stripe,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SwatchPainter old) => old.kind != kind;
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      const SizedBox(height: 8),
      child,
    ],
  );
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
            TextSpan(text: value),
          ],
        ),
        style: theme.textTheme.bodyLarge,
      ),
    );
  }
}
