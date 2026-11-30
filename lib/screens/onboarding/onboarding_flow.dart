import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants.dart';
import '../../core/utils/validators.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/profile_repository.dart';
import '../../providers/profile_provider.dart';
import '../../services/onboarding_service.dart';
import '../../widgets/fit_life_layout.dart';
import '../dashboard/body_silhouette.dart';
import '../dashboard/dashboard_reading.dart';
import 'onboarding_header.dart';

/// Flujo local de bienvenida y personalización en 3 pasos.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key, this.isEditing = false});

  final bool isEditing;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final _step1Key = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _height;

  int _step = 0;
  int? _weeklySessions;
  late Set<OnboardingGoal> _goals;
  late SilhouetteStyle _silhouette;
  bool _saving = false;
  bool _changingTheme = false;
  ThemeMode? _failedTheme;
  String? _saveError;
  String? _themeError;

  bool get _busy => _saving || _changingTheme;
  static const _unconfirmedProfile =
      'No se pudo confirmar el guardado del perfil. Inténtalo de nuevo.';

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileProvider>().profile;
    final onboarding = context.read<OnboardingService>();
    final hasCustomName =
        profile.name.trim().isNotEmpty &&
        profile.name.trim() != Defaults.profileName;
    _name = TextEditingController(text: hasCustomName ? profile.name : '');
    _height = TextEditingController(
      text: widget.isEditing && profile.heightCm != Defaults.heightCm
          ? _formatNum(profile.heightCm)
          : '',
    );
    _weeklySessions = widget.isEditing ? profile.weeklyWorkoutGoal : null;
    _goals = Set.of(onboarding.focusGoals);
    _silhouette = onboarding.silhouetteStyle;
    if (widget.isEditing) {
      _step = 1;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _height.dispose();
    super.dispose();
  }

  static String _formatNum(double v) => v == v.roundToDouble()
      ? v.toInt().toString()
      : v.toString().replaceAll('.', ',');

  void _back() {
    if (_busy) return;
    if (_step > (widget.isEditing ? 1 : 0)) {
      setState(() {
        _saveError = null;
        _step--;
      });
    } else if (widget.isEditing) {
      Navigator.of(context).pop(false);
    }
  }

  Future<void> _skip() async {
    if (_busy) return;
    if (widget.isEditing) {
      Navigator.of(context).pop(false);
      return;
    }
    setState(() {
      _saving = true;
      _saveError = null;
    });
    final onboarding = context.read<OnboardingService>();
    final ok = await onboarding.skip();
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (!ok) _saveError = onboarding.error;
    });
  }

  void _nextFromStep1() {
    if (!_step1Key.currentState!.validate()) return;
    setState(() => _step = 2);
  }

  Future<void> _changeTheme(ThemeMode mode) async {
    if (_busy) return;
    final provider = context.read<ProfileProvider>();
    if (_failedTheme == null && provider.themeMode == mode) return;
    final onboarding = context.read<OnboardingService>();
    setState(() => _changingTheme = true);
    String? error;
    try {
      final stored = await _readStoredProfile();
      error = await _saveProfile(
        provider,
        onboarding,
        stored.copyWith(themeMode: mode),
      );
    } catch (_) {
      error = _unconfirmedProfile;
    }
    if (!mounted) return;
    setState(() {
      _changingTheme = false;
      _failedTheme = error == null ? null : mode;
      _themeError = error;
    });
  }

  Future<String?> _saveProfile(
    ProfileProvider provider,
    OnboardingService onboarding,
    UserProfile expected,
  ) async {
    try {
      if (!await onboarding.begin()) return onboarding.error;
      await provider.update(expected);
      final updateFailed = provider.error != null;
      // Punto de integración con B: usar el resultado confirmado de update
      // cuando el repositorio propague los rechazos de cada escritura.
      final stored = await _readStoredProfile();
      return !updateFailed && mapEquals(stored.toMap(), expected.toMap())
          ? null
          : _unconfirmedProfile;
    } catch (_) {
      return _unconfirmedProfile;
    }
  }

  Future<UserProfile> _readStoredProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return const ProfileRepository().load();
  }

  Future<void> _finish() async {
    if (_busy || _failedTheme != null) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    final profileProvider = context.read<ProfileProvider>();
    final onboarding = context.read<OnboardingService>();
    final nameInput = _name.text.trim();
    final heightText = _height.text.trim();
    final parsedHeight = heightText.isEmpty
        ? null
        : Validators.parseNumber(heightText);

    final updatedProfile = profileProvider.profile.copyWith(
      name: nameInput.isEmpty ? null : nameInput,
      heightCm: parsedHeight,
      weeklyWorkoutGoal: _weeklySessions,
    );

    if (nameInput.isNotEmpty ||
        parsedHeight != null ||
        _weeklySessions != null) {
      final error = await _saveProfile(
        profileProvider,
        onboarding,
        updatedProfile,
      );
      if (!mounted) return;
      if (error != null) {
        setState(() {
          _saving = false;
          _saveError = error;
        });
        return;
      }
    }

    final ok = await onboarding.complete(
      silhouetteStyle: _silhouette,
      focusGoals: _goals,
    );
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _saving = false;
        _saveError =
            onboarding.error ?? 'No se pudo finalizar la configuración.';
      });
      return;
    }
    setState(() => _saving = false);
    if (widget.isEditing && Navigator.of(context).canPop()) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPop = widget.isEditing ? _step == 1 : _step == 0;
    return PopScope(
      canPop: canPop && !_busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !canPop) _back();
      },
      child: OnboardingScaffold(
        stepLabel: _step == 0 ? null : '$_step de 3',
        onBack: (_step > 0 || widget.isEditing) ? _back : null,
        child: PageWidth(
          maxWidth: 560,
          child: switch (_step) {
            0 => _welcomeBody(context),
            1 => _step1Body(context),
            2 => _step2Body(context),
            _ => _step3Body(context),
          },
        ),
      ),
    );
  }

  Widget _welcomeBody(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      children: [
        Text('Bienvenido a FitLife', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 12),
        Text(
          'Organiza tus entrenamientos y registra tu progreso.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (_saveError != null) ...[
          const SizedBox(height: 16),
          LoadNotice(message: _saveError!),
        ],
        const SizedBox(height: 32),
        FilledButton(
          onPressed: _saving ? null : () => setState(() => _step = 1),
          child: const Text('Comenzar'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _saving ? null : _skip,
          child: const Text('Configurar después'),
        ),
      ],
    );
  }

  Widget _step1Body(BuildContext context) {
    final theme = Theme.of(context);
    return Form(
      key: _step1Key,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        children: [
          Semantics(
            header: true,
            child: Text('Sobre ti', style: theme.textTheme.headlineMedium),
          ),
          const SizedBox(height: 8),
          Text(
            'Estos datos son opcionales. Puedes dejarlos vacíos y completarlos más adelante.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            key: const ValueKey('onboarding-name'),
            controller: _name,
            maxLength: 30,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nombre (opcional)',
              hintText: 'Cómo quieres que te saludemos',
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return null;
              return Validators.maxLength(30)(v);
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const ValueKey('onboarding-height'),
            controller: _height,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Altura (opcional)',
              suffixText: 'cm',
              helperText: 'Rango permitido: 100 a 250 cm.',
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return null;
              return Validators.numberInRange(100, 250)(v);
            },
          ),
          const SizedBox(height: 12),
          Text(
            'Podrás registrar tu peso inicial en Registro › Peso.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _nextFromStep1,
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
  }

  Widget _step2Body(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      children: [
        Semantics(
          header: true,
          child: Text('Tus objetivos', style: theme.textTheme.headlineMedium),
        ),
        const SizedBox(height: 8),
        Text(
          'Elige uno o varios enfoques si lo deseas.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final goal in OnboardingGoal.values)
              FilterChip(
                label: Text(goal.label),
                selected: _goals.contains(goal),
                onSelected: (selected) => setState(() {
                  if (selected) {
                    _goals.add(goal);
                  } else {
                    _goals.remove(goal);
                  }
                }),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          child: Text(
            'Sesiones por semana (opcional)',
            style: theme.textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Aún no lo sé'),
              selected: _weeklySessions == null,
              onSelected: (_) => setState(() => _weeklySessions = null),
            ),
            for (var n = 1; n <= 7; n++)
              ChoiceChip(
                label: Text('$n'),
                selected: _weeklySessions == n,
                onSelected: (_) => setState(() => _weeklySessions = n),
              ),
          ],
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => setState(() => _step = 3),
          child: const Text('Continuar'),
        ),
      ],
    );
  }

  Widget _step3Body(BuildContext context) {
    final theme = Theme.of(context);
    final themeMode = context.select<ProfileProvider, ThemeMode>(
      (p) => p.themeMode,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      children: [
        Semantics(
          header: true,
          child: Text('A tu manera', style: theme.textTheme.headlineMedium),
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text('Silueta en Inicio', style: theme.textTheme.titleMedium),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final (index, option) in SilhouetteStyle.values.indexed) ...[
              if (index > 0) const SizedBox(width: 8),
              Expanded(
                child: _SilhouetteOption(
                  style: option,
                  selected: _silhouette == option,
                  onTap: () => setState(() => _silhouette = option),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          child: Text('Apariencia', style: theme.textTheme.titleMedium),
        ),
        const SizedBox(height: 8),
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
                onSelected: _busy ? null : (_) => _changeTheme(mode),
              ),
          ],
        ),
        if (_themeError case final error?) ...[
          const SizedBox(height: 16),
          LoadNotice(
            message: error,
            onRetry: _busy ? null : () => _changeTheme(_failedTheme!),
          ),
        ],
        if (_saveError != null) ...[
          const SizedBox(height: 16),
          LoadNotice(
            message: _saveError!,
            onRetry: _busy || _failedTheme != null ? null : _finish,
          ),
        ],
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _busy || _failedTheme != null ? null : _finish,
          child: Text(
            _saving
                ? 'Guardando…'
                : widget.isEditing
                ? 'Guardar preferencias'
                : 'Empezar',
          ),
        ),
      ],
    );
  }
}

class _SilhouetteOption extends StatelessWidget {
  const _SilhouetteOption({
    required this.style,
    required this.selected,
    required this.onTap,
  });

  final SilhouetteStyle style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Silueta ${style.label}',
      excludeSemantics: true,
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BodySilhouette(
                  metric: DashboardMetric.hydration,
                  fraction: 0.5,
                  style: style,
                  size: const Size(48, 84),
                ),
                const SizedBox(height: 8),
                Text(
                  style.label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: selected
                        ? scheme.onPrimaryContainer
                        : scheme.onSurface,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
