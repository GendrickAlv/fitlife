import 'dart:async';
import 'dart:convert';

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

/// Acceso al almacenamiento local de E y a las claves anteriores.
abstract class OnboardingStore {
  Future<void> reload();
  Future<int?> getInt(String key);
  Future<String?> getString(String key);
  Future<List<String>?> getStringList(String key);
  Future<bool> containsKey(String key);
  Future<bool> setString(String key, String value);
}

class SharedPreferencesOnboardingStore implements OnboardingStore {
  const SharedPreferencesOnboardingStore();

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  @override
  Future<void> reload() async => (await _prefs).reload();

  @override
  Future<int?> getInt(String key) async => (await _prefs).getInt(key);

  @override
  Future<String?> getString(String key) async => (await _prefs).getString(key);

  @override
  Future<List<String>?> getStringList(String key) async =>
      (await _prefs).getStringList(key);

  @override
  Future<bool> containsKey(String key) async => (await _prefs).containsKey(key);

  @override
  Future<bool> setString(String key, String value) async =>
      (await _prefs).setString(key, value);
}

typedef _OnboardingPreferences = ({
  OnboardingStatus status,
  SilhouetteStyle silhouette,
  Set<OnboardingGoal> goals,
});

/// Persistencia local exclusiva del flujo de bienvenida y personalización.
class OnboardingService extends ChangeNotifier {
  OnboardingService({OnboardingStore? store})
    : _store = store ?? const SharedPreferencesOnboardingStore();

  static const int currentVersion = 1;

  static const _kSnapshot = 'e04_onboarding_snapshot';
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

  final OnboardingStore _store;
  Future<void> _queue = Future<void>.value();

  bool _isLoading = true;
  bool _initialized = false;
  bool _awaitingRecords = false;
  bool _hasSnapshot = false;
  String? _error;
  _OnboardingPreferences _preferences = (
    status: OnboardingStatus.pending,
    silhouette: SilhouetteStyle.neutral,
    goals: const <OnboardingGoal>{},
  );

  bool get isLoading => _isLoading;
  bool get initialized => _initialized;
  bool get awaitingRecords => _awaitingRecords;
  String? get error => _error;
  OnboardingStatus get status => _preferences.status;
  bool get shouldShowOnboarding =>
      _initialized && status == OnboardingStatus.pending;
  SilhouetteStyle get silhouetteStyle => _preferences.silhouette;
  Set<OnboardingGoal> get focusGoals => _preferences.goals;

  Future<T> _serialized<T>(Future<T> Function() action) {
    final result = Completer<T>();
    _queue = _queue.then((_) async {
      try {
        result.complete(await action());
      } catch (error, stack) {
        result.completeError(error, stack);
      }
    });
    return result.future;
  }

  /// Carga el estado inicial desde el almacenamiento de la plataforma.
  Future<void> load({
    bool hasExistingRecords = false,
    bool hasRecordErrors = false,
    bool recordsLoaded = false,
  }) => _serialized(() async {
    _isLoading = true;
    _initialized = false;
    _awaitingRecords = false;
    _error = null;
    notifyListeners();
    try {
      await _store.reload();
      final snapshot = await _store.getString(_kSnapshot);
      _hasSnapshot = snapshot != null;
      if (snapshot != null) {
        _preferences = _decodeSnapshot(snapshot);
        _initialized = true;
        return;
      }

      _preferences = await _readE03();
      if (status != OnboardingStatus.pending) {
        _initialized = true;
        return;
      }

      var hasLegacyProfile = false;
      for (final key in _legacyProfileKeys) {
        if (await _store.containsKey(key)) {
          hasLegacyProfile = true;
          break;
        }
      }
      await _resolveUnmarked(
        hasExistingRecords: hasLegacyProfile || hasExistingRecords,
        hasRecordErrors: hasRecordErrors,
        recordsLoaded: recordsLoaded,
      );
    } catch (_) {
      _error = 'No se pudo comprobar el estado inicial.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  });

  /// Resuelve el arranque en cuanto hay evidencia suficiente en SQLite.
  Future<void> resolveRecords({
    required bool hasExistingRecords,
    required bool hasRecordErrors,
    required bool recordsLoaded,
  }) async {
    if (!_awaitingRecords) return;
    if (hasExistingRecords) {
      _awaitingRecords = false;
      _preferences = _legacyPreferences;
      _initialized = true;
      unawaited(
        _serialized(() async {
          try {
            await _persist(_preferences);
          } catch (_) {
            // Los registros confirmados permiten entrar aunque falle el marcador.
          }
        }),
      );
    } else {
      _resolveEmpty(
        hasRecordErrors: hasRecordErrors,
        recordsLoaded: recordsLoaded,
      );
    }
    notifyListeners();
  }

  _OnboardingPreferences get _legacyPreferences => (
    status: OnboardingStatus.legacy,
    silhouette: silhouetteStyle,
    goals: focusGoals,
  );

  Future<void> _resolveUnmarked({
    required bool hasExistingRecords,
    required bool hasRecordErrors,
    required bool recordsLoaded,
  }) async {
    _awaitingRecords = false;
    if (hasExistingRecords) {
      try {
        await _persist(_legacyPreferences);
        _initialized = true;
      } catch (_) {
        _error = 'No se pudo confirmar el estado del perfil existente.';
      }
      return;
    }
    _resolveEmpty(
      hasRecordErrors: hasRecordErrors,
      recordsLoaded: recordsLoaded,
    );
  }

  void _resolveEmpty({
    required bool hasRecordErrors,
    required bool recordsLoaded,
  }) {
    _awaitingRecords = !recordsLoaded;
    if (!recordsLoaded) {
      return;
    }
    if (hasRecordErrors) {
      _error = 'No se pudieron comprobar tus registros previos.';
      return;
    }
    _initialized = true;
  }

  /// Registra el inicio antes de que el flujo pueda crear claves de perfil.
  Future<bool> begin() => _serialized(() async {
    if (_initialized && (_hasSnapshot || status != OnboardingStatus.pending)) {
      return true;
    }
    return _save(
      _preferences,
      'No se pudo guardar el inicio de la configuración.',
    );
  });

  Future<bool> skip() => _serialized(
    () => _save((
      status: OnboardingStatus.skipped,
      silhouette: silhouetteStyle,
      goals: focusGoals,
    ), 'No se pudo confirmar la omisión en el dispositivo.'),
  );

  Future<bool> complete({
    required SilhouetteStyle silhouetteStyle,
    required Set<OnboardingGoal> focusGoals,
  }) {
    final goals = Set<OnboardingGoal>.unmodifiable(focusGoals);
    return _serialized(
      () => _save((
        status: OnboardingStatus.completed,
        silhouette: silhouetteStyle,
        goals: goals,
      ), 'No se pudo guardar la configuración. Inténtalo de nuevo.'),
    );
  }

  Future<bool> setSilhouetteStyle(SilhouetteStyle style) => _serialized(
    () => _save((
      status: status,
      silhouette: style,
      goals: focusGoals,
    ), 'No se pudo guardar la silueta.'),
  );

  Future<bool> _save(_OnboardingPreferences next, String errorMessage) async {
    try {
      if (!_initialized) throw StateError('Onboarding is not initialized');
      await _persist(next);
      _error = null;
      return true;
    } catch (_) {
      _error = errorMessage;
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<void> _persist(_OnboardingPreferences next) async {
    final snapshot = jsonEncode({
      'version': currentVersion,
      'status': next.status.name,
      'silhouette': next.silhouette.name,
      'goals': next.goals.map((goal) => goal.name).toList(),
    });
    bool written;
    try {
      written = await _store.setString(_kSnapshot, snapshot);
    } finally {
      // SharedPreferences modifica su caché antes de que responda la plataforma.
      await _store.reload();
    }
    if (!written || await _store.getString(_kSnapshot) != snapshot) {
      throw StateError('Unconfirmed onboarding write');
    }
    _preferences = next;
    _hasSnapshot = true;
  }

  _OnboardingPreferences _decodeSnapshot(String snapshot) {
    final data = jsonDecode(snapshot) as Map<String, dynamic>;
    if (data['version'] != currentVersion) {
      throw const FormatException('Unsupported onboarding version');
    }
    return (
      status: OnboardingStatus.values.byName(data['status'] as String),
      silhouette: SilhouetteStyle.values.byName(data['silhouette'] as String),
      goals: _parseGoals(data['goals'] as List<dynamic>),
    );
  }

  Future<_OnboardingPreferences> _readE03() async {
    final version = await _store.getInt(_kVersion);
    final rawStatus = await _store.getString(_kStatus);
    return (
      status: OnboardingStatus.values.firstWhere(
        (status) => version != null && status.name == rawStatus,
        orElse: () => OnboardingStatus.pending,
      ),
      silhouette: SilhouetteStyle.fromStorage(
        await _store.getString(_kSilhouette),
      ),
      goals: _parseGoals(await _store.getStringList(_kGoals) ?? const []),
    );
  }

  Set<OnboardingGoal> _parseGoals(List<dynamic> names) => Set.unmodifiable(
    OnboardingGoal.values.where((goal) => names.contains(goal.name)),
  );
}
