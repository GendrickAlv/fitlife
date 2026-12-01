import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/mutation_result.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/weight_unit.dart';
import '../../data/models/weight_entry.dart';
import '../../providers/weight_provider.dart';
import '../../providers/weight_unit_provider.dart';
import '../../widgets/fit_life_layout.dart';
import '../../widgets/app_snack.dart';

/// Formulario para crear (o editar si se pasa [entry]) un registro de peso.
class WeightFormScreen extends StatefulWidget {
  /// Crea el formulario.
  const WeightFormScreen({super.key, this.entry, this.initialDate});

  /// Registro a editar; null para crear uno nuevo.
  final WeightEntry? entry;
  final DateTime? initialDate;

  @override
  State<WeightFormScreen> createState() => _WeightFormScreenState();
}

class _WeightFormScreenState extends State<WeightFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _weight;
  late final TextEditingController _note;
  late final WeightUnit _unit;
  late final String? _initialWeightText;
  late DateTime _date;
  bool _saving = false;
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    _unit = WeightUnitProvider.readOf(context);
    _initialWeightText = e == null
        ? null
        : WeightUnits.formatInput(e.weightKg, _unit);
    _weight = TextEditingController(text: _initialWeightText ?? '');
    _note = TextEditingController(text: e?.note ?? '');
    _date = e?.date ?? widget.initialDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _weight.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(now) ? now : _date,
      firstDate: DateTime(2000),
      lastDate: now,
      locale: const Locale('es'),
    );
    if (picked == null) return;
    setState(() {
      // Conserva la hora del registro para mantener el orden dentro del día.
      _date = DateUtilsX.isSameDay(picked, now)
          ? now
          : DateTime(picked.year, picked.month, picked.day, 12);
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }
    setState(() => _saving = true);
    final provider = context.read<WeightProvider>();
    final weightKg = WeightUnits.resolveCanonicalKg(
      rawText: _weight.text,
      unit: _unit,
      originalKg: widget.entry?.weightKg,
      initialFormatted: _initialWeightText,
    )!;
    final entry = WeightEntry(
      id: widget.entry?.id,
      weightKg: weightKg,
      date: _date,
      note: _note.text.trim(),
    );
    final result = _isEditing
        ? await provider.update(entry)
        : await provider.add(entry);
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
        _isEditing ? 'Registro actualizado' : 'Peso registrado',
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar peso' : 'Registrar peso'),
      ),
      body: PageWidth(
        child: SafeArea(
          child: Form(
            key: _formKey,
            autovalidateMode: _autovalidate,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  key: const Key('weightField'),
                  controller: _weight,
                  autofocus: !_isEditing,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Peso',
                    suffixText: _unit.symbol,
                    prefixIcon: const Icon(Icons.monitor_weight_outlined),
                  ),
                  validator: WeightUnits.validator(
                    unit: _unit,
                    minKg: 20,
                    maxKg: 400,
                    originalKg: widget.entry?.weightKg,
                    initialFormatted: _initialWeightText,
                  ),
                ),
                const SizedBox(height: 16),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _pickDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Fecha',
                      prefixIcon: Icon(Icons.event_outlined),
                      suffixIcon: Icon(Icons.arrow_drop_down),
                    ),
                    child: Text(Fmt.date(_date)),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('noteField'),
                  controller: _note,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Nota (opcional)',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                  validator: Validators.maxLength(120),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: const Text('Guardar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
