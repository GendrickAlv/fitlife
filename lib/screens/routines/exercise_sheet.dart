import 'package:material_ui/material_ui.dart';

import '../../core/utils/validators.dart';
import '../../core/utils/weight_unit.dart';
import '../../data/models/routine.dart';
import '../../providers/weight_unit_provider.dart';
import 'form_helpers.dart';
import '../../widgets/fit_life_layout.dart';

/// Hoja inferior con formulario validado para crear o editar un [Exercise].
///
/// Devuelve el ejercicio resultante, o null si se cancela.
class ExerciseSheet extends StatefulWidget {
  /// Crea la hoja. [exercise] se pasa al editar.
  const ExerciseSheet({super.key, this.exercise});

  final Exercise? exercise;

  /// Muestra la hoja y devuelve el ejercicio guardado.
  static Future<Exercise?> show(BuildContext context, {Exercise? exercise}) {
    return showModalBottomSheet<Exercise>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ExerciseSheet(exercise: exercise),
    );
  }

  @override
  State<ExerciseSheet> createState() => _ExerciseSheetState();
}

class _ExerciseSheetState extends State<ExerciseSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _sets;
  late final TextEditingController _reps;
  late final TextEditingController _weight;
  late final TextEditingController _rest;
  late final TextEditingController _seconds;
  late final TextEditingController _distance;
  late final WeightUnit _unit;
  late final String? _initialWeightText;
  late ExerciseTracking _tracking;
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    final e = widget.exercise;
    _unit = WeightUnitProvider.readOf(context);
    _name = TextEditingController(text: e?.name ?? '');
    _sets = TextEditingController(text: e?.sets.toString() ?? '');
    _reps = TextEditingController(text: e?.reps.toString() ?? '');
    _initialWeightText = e?.weightKg == null
        ? null
        : WeightUnits.formatInput(e!.weightKg!, _unit, maxDecimals: 2);
    _weight = TextEditingController(text: _initialWeightText ?? '');
    _rest = TextEditingController(text: e?.restSeconds?.toString() ?? '');
    _tracking = e?.tracking ?? ExerciseTracking.repetitions;
    if (_tracking != ExerciseTracking.repetitions && e?.reps == 0) {
      _reps.clear();
    }
    _seconds = TextEditingController(
      text: e?.durationSeconds?.toString() ?? '',
    );
    _distance = TextEditingController(
      text: e?.distanceKm == null ? '' : FormRules.num(e!.distanceKm!),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _sets.dispose();
    _reps.dispose();
    _weight.dispose();
    _rest.dispose();
    _seconds.dispose();
    _distance.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }
    final weight = WeightUnits.resolveCanonicalKg(
      rawText: _weight.text,
      unit: _unit,
      originalKg: widget.exercise?.weightKg,
      initialFormatted: _initialWeightText,
    );
    final rest = _rest.text.trim().isEmpty
        ? null
        : Validators.parseNumber(_rest.text)!.round();
    final reps = _tracking == ExerciseTracking.repetitions;
    Navigator.of(context).pop(
      Exercise(
        name: _name.text.trim(),
        sets: Validators.parseNumber(_sets.text)!.round(),
        reps: reps ? Validators.parseNumber(_reps.text)!.round() : 0,
        weightKg: reps ? weight : null,
        restSeconds: rest,
        catalogExerciseId: widget.exercise?.catalogExerciseId,
        tracking: _tracking,
        durationSeconds: _tracking == ExerciseTracking.duration
            ? Validators.parseNumber(_seconds.text)!.round()
            : null,
        distanceKm: _tracking == ExerciseTracking.distance
            ? Validators.parseNumber(_distance.text)
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Form(
          key: _formKey,
          autovalidateMode: _autovalidate,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.exercise == null
                    ? 'Nuevo ejercicio'
                    : 'Editar ejercicio',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) {
                  final base = Validators.required(v, 'El nombre');
                  if (base != null) return base;
                  return Validators.maxLength(50)(v);
                },
              ),
              const SizedBox(height: 12),
              SegmentedButton<ExerciseTracking>(
                segments: const [
                  ButtonSegment(
                    value: ExerciseTracking.repetitions,
                    label: Text('Repeticiones'),
                  ),
                  ButtonSegment(
                    value: ExerciseTracking.duration,
                    label: Text('Tiempo'),
                  ),
                  ButtonSegment(
                    value: ExerciseTracking.distance,
                    label: Text('Distancia'),
                  ),
                ],
                selected: {_tracking},
                showSelectedIcon: false,
                onSelectionChanged: (v) => setState(() => _tracking = v.first),
              ),
              const SizedBox(height: 12),
              AdaptivePair(
                first: TextFormField(
                  controller: _sets,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Series'),
                  validator: FormRules.intInRange(1, 20),
                ),
                second: switch (_tracking) {
                  ExerciseTracking.repetitions => TextFormField(
                    key: const ValueKey('reps'),
                    controller: _reps,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Reps'),
                    validator: FormRules.intInRange(1, 100),
                  ),
                  ExerciseTracking.duration => TextFormField(
                    key: const ValueKey('seconds'),
                    controller: _seconds,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Segundos por serie',
                    ),
                    validator: FormRules.intInRange(5, 3600),
                  ),
                  ExerciseTracking.distance => TextFormField(
                    key: const ValueKey('distance'),
                    controller: _distance,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Distancia (km)',
                    ),
                    validator: Validators.numberInRange(0.1, 100),
                  ),
                },
              ),
              const SizedBox(height: 12),
              AdaptivePair(
                first: _tracking == ExerciseTracking.repetitions
                    ? TextFormField(
                        controller: _weight,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'Peso (${_unit.symbol})',
                          helperText: 'Opcional',
                        ),
                        validator: WeightUnits.validator(
                          unit: _unit,
                          minKg: 0,
                          maxKg: 500,
                          optional: true,
                          originalKg: widget.exercise?.weightKg,
                          initialFormatted: _initialWeightText,
                        ),
                      )
                    : const SizedBox.shrink(),
                second: TextFormField(
                  controller: _rest,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Descanso (s)',
                    helperText: 'Opcional',
                  ),
                  validator: FormRules.optionalIntInRange(0, 600),
                  onFieldSubmitted: (_) => _submit(),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _submit,
                child: Text(widget.exercise == null ? 'Añadir' : 'Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
