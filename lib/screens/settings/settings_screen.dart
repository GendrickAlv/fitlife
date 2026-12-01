import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/weight_unit.dart';
import '../../data/models/user_profile.dart';
import '../../providers/profile_provider.dart';
import '../../providers/weight_unit_provider.dart';
import '../../services/onboarding_service.dart';
import '../../widgets/app_snack.dart';
import '../../widgets/fit_life_layout.dart';
import '../../widgets/section_header.dart';
import '../onboarding/onboarding_flow.dart';

/// Pantalla de perfil y ajustes.
class SettingsScreen extends StatefulWidget {
  /// Crea la pantalla.
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _height;
  late final TextEditingController _goalWeight;
  late final TextEditingController _water;
  late final TextEditingController _steps;
  late final TextEditingController _workouts;
  late WeightUnit _goalUnit;
  double? _canonicalGoalWeightKg;
  String _initialGoalWeightText = '';
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;
  bool _saving = false;
  bool _openingPreferences = false;

  bool get _busy => _saving || _openingPreferences;

  @override
  void initState() {
    super.initState();
    final p = context.read<ProfileProvider>().profile;
    _goalUnit = WeightUnitProvider.readOf(context);
    _canonicalGoalWeightKg = p.goalWeightKg;
    _initialGoalWeightText = p.goalWeightKg == null
        ? ''
        : WeightUnits.formatInput(p.goalWeightKg!, _goalUnit);
    _name = TextEditingController(text: p.name)..addListener(_onName);
    _height = TextEditingController(text: _num(p.heightCm));
    _goalWeight = TextEditingController(text: _initialGoalWeightText);
    _water = TextEditingController(text: '${p.dailyWaterGoalMl}');
    _steps = TextEditingController(text: '${p.dailyStepGoal}');
    _workouts = TextEditingController(text: '${p.weeklyWorkoutGoal}');
  }

  @override
  void dispose() {
    _name.dispose();
    _height.dispose();
    _goalWeight.dispose();
    _water.dispose();
    _steps.dispose();
    _workouts.dispose();
    super.dispose();
  }

  void _onName() => setState(() {});

  static String _num(double v) => v == v.roundToDouble()
      ? v.toInt().toString()
      : v.toString().replaceAll('.', ',');

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty);
    if (parts.isEmpty) return '?';
    final list = parts.toList();
    final first = list.first[0];
    final second = list.length > 1 ? list[1][0] : '';
    return (first + second).toUpperCase();
  }

  String? _validateGoalWeight(String? v) => WeightUnits.validator(
    unit: _goalUnit,
    minKg: 20,
    maxKg: 400,
    optional: true,
  )(v);

  Future<void> _save() async {
    if (_busy) return;
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }
    setState(() => _saving = true);
    final provider = context.read<ProfileProvider>();
    final goalText = _goalWeight.text.trim();
    final resolvedGoalKg = goalText.isEmpty
        ? null
        : WeightUnits.resolveCanonicalKg(
            rawText: goalText,
            unit: _goalUnit,
            originalKg: _canonicalGoalWeightKg,
            initialFormatted: _initialGoalWeightText,
          );
    final updated = provider.profile.copyWith(
      name: _name.text.trim(),
      heightCm: Validators.parseNumber(_height.text)!,
      goalWeightKg: resolvedGoalKg,
      clearGoalWeight: goalText.isEmpty,
      dailyWaterGoalMl: Validators.parseNumber(_water.text)!.toInt(),
      dailyStepGoal: Validators.parseNumber(_steps.text)!.toInt(),
      weeklyWorkoutGoal: Validators.parseNumber(_workouts.text)!.toInt(),
    );
    await provider.update(updated);
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (provider.error == null) {
        _canonicalGoalWeightKg = updated.goalWeightKg;
        _initialGoalWeightText = updated.goalWeightKg == null
            ? ''
            : WeightUnits.formatInput(updated.goalWeightKg!, _goalUnit);
      }
    });
    if (provider.error != null) {
      AppSnack.error(context, provider.error!);
    } else {
      AppSnack.success(context, 'Perfil guardado');
    }
  }

  Future<void> _changeWeightUnit(
    WeightUnitProvider provider,
    WeightUnit next,
  ) async {
    if (_busy || provider.unit == next) return;
    setState(() => _saving = true);
    final ok = await provider.setUnit(next);
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (ok) {
        final previousUnit = _goalUnit;
        _goalUnit = next;
        final currentText = _goalWeight.text.trim();
        final newInitial = _canonicalGoalWeightKg == null
            ? ''
            : WeightUnits.formatInput(_canonicalGoalWeightKg!, next);
        if (currentText.isEmpty) {
          _initialGoalWeightText = newInitial;
        } else if (_canonicalGoalWeightKg != null &&
            currentText == _initialGoalWeightText) {
          _initialGoalWeightText = newInitial;
          _goalWeight.text = newInitial;
        } else {
          final parsed = Validators.parseNumber(currentText);
          if (parsed != null && parsed.isFinite) {
            final kg = WeightUnits.displayToKg(parsed, previousUnit);
            _goalWeight.text = WeightUnits.formatInput(kg, next);
          }
          _initialGoalWeightText = newInitial;
        }
      }
    });
    if (!ok) {
      AppSnack.error(
        context,
        provider.error ?? 'No se pudo guardar la unidad de peso.',
      );
    }
  }

  Future<void> _changeTheme(ThemeMode mode) async {
    final provider = context.read<ProfileProvider>();
    if (_busy || provider.themeMode == mode) return;
    setState(() => _saving = true);
    await provider.update(provider.profile.copyWith(themeMode: mode));
    if (!mounted) return;
    setState(() => _saving = false);
    if (provider.error != null) {
      AppSnack.error(context, 'No se pudo guardar el tema.');
    }
  }

  bool _hasUnsavedEdits(UserProfile p) {
    final goalText = p.goalWeightKg == null
        ? ''
        : WeightUnits.formatInput(p.goalWeightKg!, _goalUnit);
    return _name.text.trim() != p.name.trim() ||
        _height.text.trim() != _num(p.heightCm) ||
        _goalWeight.text.trim() != goalText ||
        _water.text.trim() != '${p.dailyWaterGoalMl}' ||
        _steps.text.trim() != '${p.dailyStepGoal}' ||
        _workouts.text.trim() != '${p.weeklyWorkoutGoal}';
  }

  void _syncControllersFromProfile(UserProfile p) {
    _canonicalGoalWeightKg = p.goalWeightKg;
    _initialGoalWeightText = p.goalWeightKg == null
        ? ''
        : WeightUnits.formatInput(p.goalWeightKg!, _goalUnit);
    _name.text = p.name;
    _height.text = _num(p.heightCm);
    _goalWeight.text = _initialGoalWeightText;
    _water.text = '${p.dailyWaterGoalMl}';
    _steps.text = '${p.dailyStepGoal}';
    _workouts.text = '${p.weeklyWorkoutGoal}';
  }

  Future<void> _openPreferencesFlow() async {
    if (_busy) return;
    _openingPreferences = true;
    try {
      await _editPreferences();
    } finally {
      _openingPreferences = false;
    }
  }

  Future<void> _editPreferences() async {
    final provider = context.read<ProfileProvider>();
    if (_hasUnsavedEdits(provider.profile)) {
      final discard = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Tienes cambios sin guardar'),
          content: const Text(
            'Si abres la configuración asistida ahora se descartarán los cambios pendientes en este formulario.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Seguir editando'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Descartar y abrir'),
            ),
          ],
        ),
      );
      if (!mounted || discard != true) return;
      _syncControllersFromProfile(provider.profile);
    }

    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const OnboardingFlow(isEditing: true),
      ),
    );
    if (!mounted) return;
    _syncControllersFromProfile(context.read<ProfileProvider>().profile);
  }

  Future<void> _changeSilhouette(
    OnboardingService service,
    SilhouetteStyle style,
  ) async {
    if (_busy || service.silhouetteStyle == style) return;
    setState(() => _saving = true);
    final ok = await service.setSilhouetteStyle(style);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!ok) {
      AppSnack.error(
        context,
        service.error ?? 'No se pudo guardar la silueta.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeMode = context.select<ProfileProvider, ThemeMode>(
      (p) => p.themeMode,
    );
    OnboardingService? onboarding;
    try {
      onboarding = context.watch<OnboardingService>();
    } on ProviderNotFoundException {
      onboarding = null;
    }
    WeightUnitProvider? weightUnitProvider;
    try {
      weightUnitProvider = context.watch<WeightUnitProvider>();
    } on ProviderNotFoundException {
      weightUnitProvider = null;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil y ajustes')),
      body: PageWidth(
        child: Form(
          key: _formKey,
          autovalidateMode: _autovalidate,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  ExcludeSemantics(
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 56,
                        minHeight: 56,
                      ),
                      padding: const EdgeInsets.all(8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        _initials(_name.text),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Perfil local',
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextFormField(
                key: const ValueKey('name_field'),
                controller: _name,
                maxLength: 30,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    Validators.required(v, 'El nombre') ??
                    Validators.maxLength(30)(v),
              ),
              const SizedBox(height: 12),
              _NumberField(
                fieldKey: const ValueKey('height_field'),
                controller: _height,
                label: 'Altura',
                suffix: 'cm',
                icon: Icons.height,
                validator: Validators.numberInRange(100, 250),
              ),
              const SizedBox(height: 12),
              _NumberField(
                fieldKey: const ValueKey('goal_weight_field'),
                controller: _goalWeight,
                label: 'Peso objetivo (opcional)',
                suffix: _goalUnit.symbol,
                icon: Icons.flag_outlined,
                validator: _validateGoalWeight,
              ),
              const SizedBox(height: 12),
              _NumberField(
                fieldKey: const ValueKey('water_field'),
                controller: _water,
                label: 'Meta diaria de agua',
                suffix: 'ml',
                icon: Icons.water_drop_outlined,
                validator: Validators.intInRange(500, 6000),
              ),
              const SizedBox(height: 12),
              _NumberField(
                fieldKey: const ValueKey('steps_field'),
                controller: _steps,
                label: 'Meta diaria de pasos',
                suffix: 'pasos',
                icon: Icons.directions_walk,
                validator: Validators.intInRange(1000, 50000),
              ),
              const SizedBox(height: 12),
              _NumberField(
                fieldKey: const ValueKey('workouts_field'),
                controller: _workouts,
                label: 'Entrenamientos por semana',
                suffix: 'sesiones',
                icon: Icons.fitness_center,
                validator: Validators.intInRange(1, 14),
                action: TextInputAction.done,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Guardar'),
              ),
              if (weightUnitProvider != null) ...[
                const SectionHeader(title: 'Unidad de peso'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final unit in WeightUnit.values)
                      ChoiceChip(
                        key: ValueKey('weight_unit_${unit.name}'),
                        label: Text(unit.label),
                        selected: weightUnitProvider.unit == unit,
                        onSelected: _saving
                            ? null
                            : (_) =>
                                  _changeWeightUnit(weightUnitProvider!, unit),
                      ),
                  ],
                ),
              ],
              const SectionHeader(title: 'Tema'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (mode, label) in const [
                    (ThemeMode.system, 'Sistema'),
                    (ThemeMode.light, 'Claro'),
                    (ThemeMode.dark, 'Oscuro'),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: themeMode == mode,
                      onSelected: _saving ? null : (_) => _changeTheme(mode),
                    ),
                ],
              ),
              if (onboarding != null) ...[
                const SectionHeader(title: 'Silueta en Inicio'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final style in SilhouetteStyle.values)
                      ChoiceChip(
                        label: Text(style.label),
                        selected: onboarding.silhouetteStyle == style,
                        onSelected: _saving
                            ? null
                            : (_) => _changeSilhouette(onboarding!, style),
                      ),
                  ],
                ),
              ],
              const SectionHeader(title: 'Aplicación'),
              if (onboarding != null) ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.tune_outlined),
                  title: const Text('Completar perfil y bienvenida'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _openPreferencesFlow,
                ),
                const Divider(),
              ],
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.directions_walk_outlined),
                title: const Text('Sensor de pasos'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.steps),
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.info_outline),
                title: const Text('Acerca de FitLife'),
                subtitle: const Text('Versión 1.0.0'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: 'FitLife',
                  applicationVersion: '1.0.0',
                  applicationIcon: const ExcludeSemantics(
                    child: FitLifeMark(symbol: true),
                  ),
                  children: const [
                    Text(
                      'Aplicación de seguimiento de entrenamientos, peso, '
                      'hidratación y pasos. Desarrollada por el Equipo 4.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.suffix,
    required this.icon,
    required this.validator,
    this.action = TextInputAction.next,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String label;
  final String suffix;
  final IconData icon;
  final String? Function(String?) validator;
  final TextInputAction action;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: fieldKey,
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: action,
      decoration: InputDecoration(
        label: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis),
        helperText: suffix,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      validator: validator,
    );
  }
}
