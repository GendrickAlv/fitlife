import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/mutation_result.dart';
import '../../core/constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../data/models/routine.dart';
import '../../providers/routine_provider.dart';
import '../../widgets/fit_life_layout.dart';
import '../../widgets/app_snack.dart';
import 'exercise_sheet.dart';
import '../../data/models/catalog_exercise.dart';
import 'library/exercise_library_screen.dart';
import 'form_helpers.dart';

/// Formulario para crear o editar una [Routine].
///
/// Si se pasa [routine] se edita; si no, se crea una nueva. [draft] rellena
/// una rutina nueva (p. ej. copiada de una plantilla) sin guardarla: solo se
/// escribe en SQLite al pulsar Crear rutina.
class RoutineFormScreen extends StatefulWidget {
  /// Crea el formulario.
  const RoutineFormScreen({super.key, this.routine, this.draft})
    : assert(routine == null || draft == null);

  final Routine? routine;

  /// Valores iniciales de una rutina nueva.
  final Routine? draft;

  @override
  State<RoutineFormScreen> createState() => _RoutineFormScreenState();
}

class _RoutineFormScreenState extends State<RoutineFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _duration;
  late final TextEditingController _calories;
  late String _category;
  late String _difficulty;
  late List<Exercise> _exercises;
  bool _exercisesError = false;
  bool _saving = false;
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  bool get _isEditing => widget.routine != null;

  @override
  void initState() {
    super.initState();
    final r = widget.routine ?? widget.draft;
    _name = TextEditingController(text: r?.name ?? '');
    _description = TextEditingController(text: r?.description ?? '');
    _duration = TextEditingController(
      text: r == null || r.durationMinutes == 0
          ? ''
          : r.durationMinutes.toString(),
    );
    _calories = TextEditingController(
      text: r?.estimatedCalories.toString() ?? '',
    );
    _category = r?.category ?? RoutineCategory.all.first;
    _difficulty = r?.difficulty ?? Difficulty.all.first;
    _exercises = [...?r?.exercises];
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _duration.dispose();
    _calories.dispose();
    super.dispose();
  }

  Future<void> _addExercise() async {
    final source = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: const Text('Desde la biblioteca'),
              subtitle: const Text('Elige uno o varios ejercicios'),
              onTap: () => Navigator.of(sheet).pop('library'),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Ejercicio propio'),
              subtitle: const Text('Escribe el nombre y los valores'),
              onTap: () => Navigator.of(sheet).pop('custom'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || source == null) return;
    if (source == 'custom') {
      final e = await ExerciseSheet.show(context);
      if (e == null) return;
      setState(() {
        _exercises.add(e);
        _exercisesError = false;
      });
      return;
    }
    final inRoutine = {
      for (final e in _exercises)
        if (e.catalogExerciseId != null) e.catalogExerciseId!,
    };
    final picked = await Navigator.of(context).push<List<CatalogExercise>>(
      MaterialPageRoute(
        builder: (_) => ExerciseLibraryScreen(
          selectionMode: true,
          alreadyInRoutine: inRoutine,
        ),
      ),
    );
    if (!mounted || picked == null || picked.isEmpty) return;
    final added = [for (final c in picked) c.toRoutineExercise()];
    setState(() {
      _exercises.addAll(added);
      _exercisesError = false;
    });
    final repeated = picked.where((c) => inRoutine.contains(c.id)).length;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          repeated == 0
              ? Fmt.plural(
                  added.length,
                  'ejercicio añadido',
                  'ejercicios añadidos',
                )
              : '${Fmt.plural(added.length, 'ejercicio añadido', 'ejercicios añadidos')}; '
                    '$repeated ya estaba en la rutina',
        ),
        action: SnackBarAction(
          label: 'Deshacer',
          onPressed: () {
            if (!mounted) return;
            setState(() {
              for (final e in added) {
                final i = _exercises.lastIndexOf(e);
                if (i >= 0) _exercises.removeAt(i);
              }
            });
          },
        ),
      ),
    );
  }

  Future<void> _editExercise(int index) async {
    final e = await ExerciseSheet.show(context, exercise: _exercises[index]);
    if (e == null) return;
    setState(() => _exercises[index] = e);
  }

  void _removeExercise(int index) {
    setState(() => _exercises.removeAt(index));
  }

  Future<void> _save() async {
    final valid = _formKey.currentState!.validate();
    setState(() => _exercisesError = _exercises.isEmpty);
    if (!valid || _exercises.isEmpty) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }
    if (_saving) return;

    setState(() => _saving = true);
    final provider = context.read<RoutineProvider>();
    final base = widget.routine;
    final routine = Routine(
      id: base?.id,
      name: _name.text.trim(),
      description: _description.text.trim(),
      category: _category,
      difficulty: _difficulty,
      durationMinutes: Validators.parseNumber(_duration.text)!.round(),
      estimatedCalories: Validators.parseNumber(_calories.text)!.round(),
      exercises: List.unmodifiable(_exercises),
      isFavorite: base?.isFavorite ?? false,
      createdAt: base?.createdAt ?? DateTime.now(),
    );
    final result = _isEditing
        ? await provider.update(routine)
        : await provider.add(routine);
    if (!mounted) return;
    if (!result.wasSaved) {
      setState(() => _saving = false);
      AppSnack.error(context, provider.error ?? 'No se pudo guardar.');
      return;
    }
    if (result == MutationResult.savedButStale) {
      // Ya se guardó: se cierra el formulario para no repetir el alta.
      AppSnack.error(context, provider.error ?? 'Se guardó; recarga la lista.');
    } else {
      AppSnack.success(
        context,
        _isEditing ? 'Rutina actualizada' : 'Rutina creada',
      );
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar rutina' : 'Nueva rutina'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(_isEditing ? 'Guardar cambios' : 'Crear rutina'),
          ),
        ),
      ),
      body: PageWidth(
        child: Form(
          key: _formKey,
          autovalidateMode: _autovalidate,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  prefixIcon: Icon(Icons.fitness_center),
                ),
                validator: (v) {
                  final base = Validators.required(v, 'El nombre');
                  if (base != null) return base;
                  return Validators.maxLength(50)(v);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _description,
                maxLines: 3,
                maxLength: 300,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes),
                ),
                validator: Validators.maxLength(300),
              ),
              const SizedBox(height: 16),
              _CategoryDropdown(
                value: _category,
                onChanged: (v) => setState(() => _category = v),
              ),
              const SizedBox(height: 16),
              Text('Dificultad', style: _labelStyle(context)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final difficulty in Difficulty.all)
                    ChoiceChip(
                      label: Text(difficulty),
                      selected: difficulty == _difficulty,
                      onSelected: (_) =>
                          setState(() => _difficulty = difficulty),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              AdaptivePair(
                first: TextFormField(
                  controller: _duration,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Duración (min)',
                  ),
                  validator: FormRules.intInRange(1, 300),
                ),
                second: TextFormField(
                  controller: _calories,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Calorías (kcal)',
                    helperText: 'Estimadas',
                  ),
                  validator: FormRules.intInRange(0, 3000),
                ),
              ),
              const SizedBox(height: 24),
              _ExercisesSection(
                exercises: _exercises,
                showError: _exercisesError,
                onAdd: _addExercise,
                onEdit: _editExercise,
                onRemove: _removeExercise,
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  TextStyle? _labelStyle(BuildContext context) {
    final theme = Theme.of(context);
    return theme.textTheme.titleSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
  }
}

class _CategoryDropdown extends StatelessWidget {
  const _CategoryDropdown({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      itemHeight: null,
      decoration: const InputDecoration(
        labelText: 'Categoría',
        prefixIcon: Icon(Icons.category_outlined),
      ),
      items: [
        for (final c in RoutineCategory.all)
          DropdownMenuItem(
            value: c,
            child: Row(
              children: [
                Icon(
                  CategoryStyle.icon(c),
                  size: 20,
                  color: CategoryStyle.color(context, c),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(c)),
              ],
            ),
          ),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}

class _ExercisesSection extends StatelessWidget {
  const _ExercisesSection({
    required this.exercises,
    required this.showError,
    required this.onAdd,
    required this.onEdit,
    required this.onRemove,
  });

  final List<Exercise> exercises;
  final bool showError;
  final VoidCallback onAdd;
  final void Function(int index) onEdit;
  final void Function(int index) onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Ejercicios (${exercises.length})',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Añadir'),
            ),
          ],
        ),
        if (showError)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Añade al menos un ejercicio',
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
            ),
          ),
        if (exercises.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Aún no hay ejercicios. Pulsa "Añadir" para empezar.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          for (var i = 0; i < exercises.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  title: Text(
                    exercises[i].name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(exerciseSummary(exercises[i])),
                  onTap: () => onEdit(i),
                  trailing: IconButton(
                    tooltip: 'Quitar ejercicio',
                    icon: Icon(Icons.delete_outline, color: scheme.error),
                    onPressed: () => onRemove(i),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

/// Resumen legible de un ejercicio según su tipo de medida:
/// "3 x 12 · 20 kg · descanso 60 s", "3 x 30 s" o "1 x 2,5 km".
String exerciseSummary(Exercise e) {
  final parts = <String>[
    switch (e.tracking) {
      ExerciseTracking.repetitions => '${e.sets} x ${e.reps}',
      ExerciseTracking.duration =>
        '${e.sets} x ${formatSeconds(e.durationSeconds ?? 0)}',
      ExerciseTracking.distance =>
        '${e.sets} x ${Fmt.decimal(e.distanceKm ?? 0, maxDecimals: 2)} km',
    },
  ];
  if (e.weightKg != null && e.tracking == ExerciseTracking.repetitions) {
    parts.add('${Fmt.decimal(e.weightKg!, maxDecimals: 2)} kg');
  }
  if (e.restSeconds != null) {
    parts.add('descanso ${Fmt.integer(e.restSeconds!)} s');
  }
  return parts.join(' · ');
}

/// "45 s", "2 min" o "1 min 30 s".
String formatSeconds(int seconds) {
  if (seconds < 60) return '$seconds s';
  final m = seconds ~/ 60;
  final s = seconds % 60;
  return s == 0 ? '$m min' : '$m min $s s';
}
