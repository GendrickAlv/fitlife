import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferencia visual de silueta para Inicio y Ajustes.
enum SilhouetteStyle {
  neutral('Neutral'),
  feminine('Femenina'),
  masculine('Masculina');

  const SilhouetteStyle(this.label);
  final String label;

  static SilhouetteStyle fromStorage(String? raw) => values.firstWhere(
    (s) => s.name == raw,
    orElse: () => SilhouetteStyle.neutral,
  );
}

/// Objetivos de enfoque opcionales del onboarding.
enum OnboardingGoal {
  active('Mantenerme activo'),
  strength('Ganar fuerza'),
  mobility('Mejorar movilidad'),
  weight('Gestionar mi peso');

  const OnboardingGoal(this.label);
  final String label;
}

enum OnboardingStatus { pending, completed, skipped, legacy }

/// Persistencia local exclusiva del flujo de bienvenida y personalización.
class OnboardingService extends ChangeNotifier {
  static const int currentVersion = 1;

  static const _kVersion = 'e03_onboarding_version';
  static const _kStatus = 'e03_onboarding_status';
  static const _kSilhouette = 'e03_silhouette_style';
  static const _kGoals = 'e03_focus_goals';

  static const _legacyProfileKeys = [
    'profile_name',
    'profile_height_cm',
    'profile_goal_weight_kg',
    'profile_daily_water_ml',
    'profile_daily_steps',
    'profile_weekly_workouts',
    'profile_theme_mode',
  ];

  bool _isLoading = true;
  bool _initialized = false;
  String? _error;
  OnboardingStatus _status = OnboardingStatus.pending;
  SilhouetteStyle _silhouetteStyle = SilhouetteStyle.neutral;
  Set<OnboardingGoal> _focusGoals = const {};

  bool get isLoading => _isLoading;
  bool get initialized => _initialized;
  String? get error => _error;
  OnboardingStatus get status => _status;
  bool get shouldShowOnboarding =>
      _initialized && _status == OnboardingStatus.pending;
  SilhouetteStyle get silhouetteStyle => _silhouetteStyle;
  Set<OnboardingGoal> get focusGoals => _focusGoals;

  /// Carga el estado inicial sin sobrescribir preferencias ni datos existentes.
  Future<void> load({bool hasExistingRecords = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedVersion = prefs.getInt(_kVersion);
      final rawStatus = prefs.getString(_kStatus);
      _silhouetteStyle = SilhouetteStyle.fromStorage(
        prefs.getString(_kSilhouette),
      );
      final rawGoals = prefs.getStringList(_kGoals) ?? const [];
      _focusGoals = {
        for (final g in rawGoals)
          ...OnboardingGoal.values.where((v) => v.name == g),
      };

      if (savedVersion != null && rawStatus != null) {
        _status = OnboardingStatus.values.firstWhere(
          (s) => s.name == rawStatus,
          orElse: () => OnboardingStatus.pending,
        );
      } else {
        final hasLegacyProfile = _legacyProfileKeys.any(prefs.containsKey);
        if (hasLegacyProfile || hasExistingRecords) {
          _status = OnboardingStatus.legacy;
          await prefs.setInt(_kVersion, currentVersion);
          await prefs.setString(_kStatus, OnboardingStatus.legacy.name);
        } else {
          _status = OnboardingStatus.pending;
        }
      }
      _initialized = true;
    } catch (e) {
      _error = 'No se pudo comprobar el estado inicial: $e';
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Marca el onboarding como omitido de forma explícita.
  Future<bool> skip() async {
    try {
      _error = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kVersion, currentVersion);
      await prefs.setString(_kStatus, OnboardingStatus.skipped.name);
      _status = OnboardingStatus.skipped;
      _initialized = true;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'No se pudo guardar la omisión: $e';
      notifyListeners();
      return false;
    }
  }

  /// Guarda preferencias visuales de E y marca el onboarding completado.
  Future<bool> complete({
    required SilhouetteStyle silhouetteStyle,
    required Set<OnboardingGoal> focusGoals,
  }) async {
    try {
      _error = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kSilhouette, silhouetteStyle.name);
      await prefs.setStringList(
        _kGoals,
        focusGoals.map((g) => g.name).toList(),
      );
      await prefs.setInt(_kVersion, currentVersion);
      await prefs.setString(_kStatus, OnboardingStatus.completed.name);
      _silhouetteStyle = silhouetteStyle;
      _focusGoals = Set.unmodifiable(focusGoals);
      _status = OnboardingStatus.completed;
      _initialized = true;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'No se pudieron guardar tus preferencias: $e';
      notifyListeners();
      return false;
    }
  }

  /// Actualiza la silueta desde Ajustes sin alterar otros datos.
  Future<bool> setSilhouetteStyle(SilhouetteStyle style) async {
    try {
      _error = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kSilhouette, style.name);
      _silhouetteStyle = style;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'No se pudo guardar la silueta: $e';
      notifyListeners();
      return false;
    }
  }
}
