import 'dart:async';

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

/// Adaptador mínimo de persistencia clave-valor para pruebas deterministas.
abstract class OnboardingStore {
  Future<int?> getInt(String key);
  Future<String?> getString(String key);
  Future<List<String>?> getStringList(String key);
  Future<bool> containsKey(String key);
  Future<bool> setInt(String key, int value);
  Future<bool> setString(String key, String value);
  Future<bool> setStringList(String key, List<String> value);
}

class SharedPreferencesOnboardingStore implements OnboardingStore {
  const SharedPreferencesOnboardingStore();

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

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
  Future<bool> setInt(String key, int value) async =>
      (await _prefs).setInt(key, value);

  @override
  Future<bool> setString(String key, String value) async =>
      (await _prefs).setString(key, value);

  @override
  Future<bool> setStringList(String key, List<String> value) async =>
      (await _prefs).setStringList(key, value);
}

/// Persistencia local exclusiva del flujo de bienvenida y personalización.
class OnboardingService extends ChangeNotifier {
  OnboardingService({OnboardingStore? store})
    : _store = store ?? const SharedPreferencesOnboardingStore();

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

  final OnboardingStore _store;
  Future<void> _queue = Future<void>.value();

  bool _isLoading = true;
  bool _initialized = false;
  bool _awaitingRecords = false;
  String? _error;
  OnboardingStatus _status = OnboardingStatus.pending;
  SilhouetteStyle _silhouetteStyle = SilhouetteStyle.neutral;
  Set<OnboardingGoal> _focusGoals = const {};

  bool get isLoading => _isLoading;
  bool get initialized => _initialized;
  bool get awaitingRecords => _awaitingRecords;
  String? get error => _error;
  OnboardingStatus get status => _status;
  bool get shouldShowOnboarding =>
      _initialized && _status == OnboardingStatus.pending;
  SilhouetteStyle get silhouetteStyle => _silhouetteStyle;
  Set<OnboardingGoal> get focusGoals => _focusGoals;

  Future<T> _serialized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _queue = _queue.then((_) async {
      try {
        completer.complete(await action());
      } catch (e, s) {
        completer.completeError(e, s);
      }
    });
    return completer.future;
  }

  /// Carga el estado inicial sin asumir primera instalación ante carga o error.
  Future<void> load({
    bool hasExistingRecords = false,
    bool hasRecordErrors = false,
    bool recordsLoaded = false,
  }) => _serialized(() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final savedVersion = await _store.getInt(_kVersion);
      final rawStatus = await _store.getString(_kStatus);
      _silhouetteStyle = SilhouetteStyle.fromStorage(
        await _store.getString(_kSilhouette),
      );
      final rawGoals = await _store.getStringList(_kGoals) ?? const [];
      _focusGoals = Set.unmodifiable({
        for (final g in rawGoals)
          ...OnboardingGoal.values.where((v) => v.name == g),
      });

      if (savedVersion != null && rawStatus != null) {
        final parsed = OnboardingStatus.values
            .where((s) => s.name == rawStatus)
            .firstOrNull;
        if (parsed != null && parsed != OnboardingStatus.pending) {
          _status = parsed;
          _awaitingRecords = false;
          _initialized = true;
        } else {
          await _resolveWithoutMarker(
            hasExistingRecords: hasExistingRecords,
            hasRecordErrors: hasRecordErrors,
            recordsLoaded: recordsLoaded,
          );
        }
      } else {
        await _resolveWithoutMarker(
          hasExistingRecords: hasExistingRecords,
          hasRecordErrors: hasRecordErrors,
          recordsLoaded: recordsLoaded,
        );
      }
    } catch (e) {
      _awaitingRecords = false;
      _error = 'No se pudo comprobar el estado inicial: $e';
    }
    _isLoading = false;
    notifyListeners();
  });

  /// Resuelve el estado pendiente una vez terminan las consultas de SQLite.
  Future<void> resolveRecords({
    required bool hasExistingRecords,
    required bool hasRecordErrors,
    required bool recordsLoaded,
  }) async {
    if (!_awaitingRecords) return;
    if (hasExistingRecords) {
      _awaitingRecords = false;
      _status = OnboardingStatus.legacy;
      _initialized = true;
      notifyListeners();
      unawaited(
        _serialized(() async {
          try {
            await _persistStatus(OnboardingStatus.legacy);
          } catch (_) {
            // La presencia de registros reales ya confirma usuario previo.
          }
        }),
      );
      return;
    }
    if (!recordsLoaded) return;
    _awaitingRecords = false;
    if (hasRecordErrors) {
      _initialized = false;
      _error = 'No se pudieron comprobar tus registros previos.';
    } else {
      _status = OnboardingStatus.pending;
      _initialized = true;
    }
    notifyListeners();
  }

  Future<void> _resolveWithoutMarker({
    required bool hasExistingRecords,
    required bool hasRecordErrors,
    required bool recordsLoaded,
  }) async {
    var hasLegacyProfile = false;
    for (final key in _legacyProfileKeys) {
      if (await _store.containsKey(key)) {
        hasLegacyProfile = true;
        break;
      }
    }

    if (hasLegacyProfile || hasExistingRecords) {
      _awaitingRecords = false;
      final ok = await _persistStatus(OnboardingStatus.legacy);
      if (!ok) {
        _error = 'No se pudo confirmar el estado del perfil existente.';
        return;
      }
      _status = OnboardingStatus.legacy;
      _initialized = true;
      return;
    }

    if (!recordsLoaded) {
      _awaitingRecords = true;
      _initialized = false;
      return;
    }

    _awaitingRecords = false;
    if (hasRecordErrors) {
      _initialized = false;
      _error = 'No se pudieron comprobar tus registros previos.';
      return;
    }

    _status = OnboardingStatus.pending;
    _initialized = true;
  }

  /// Marca el onboarding como omitido de forma explícita.
  Future<bool> skip() => _serialized(() async {
    try {
      _error = null;
      final ok = await _persistStatus(OnboardingStatus.skipped);
      if (!ok) {
        _error = 'No se pudo confirmar la omisión en el dispositivo.';
        notifyListeners();
        return false;
      }
      _status = OnboardingStatus.skipped;
      _awaitingRecords = false;
      _initialized = true;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'No se pudo guardar la omisión: $e';
      notifyListeners();
      return false;
    }
  });

  /// Guarda preferencias visuales de E y marca completado solo si todo persiste.
  Future<bool> complete({
    required SilhouetteStyle silhouetteStyle,
    required Set<OnboardingGoal> focusGoals,
  }) => _serialized(() async {
    try {
      _error = null;
      final savedSilhouette = await _store.setString(
        _kSilhouette,
        silhouetteStyle.name,
      );
      final savedGoals = await _store.setStringList(
        _kGoals,
        focusGoals.map((g) => g.name).toList(),
      );
      if (!savedSilhouette || !savedGoals) {
        _error = 'No se pudieron guardar tus preferencias visuales.';
        notifyListeners();
        return false;
      }
      final savedStatus = await _persistStatus(OnboardingStatus.completed);
      if (!savedStatus) {
        _error = 'No se pudo confirmar el cierre de la configuración.';
        notifyListeners();
        return false;
      }
      _silhouetteStyle = silhouetteStyle;
      _focusGoals = Set.unmodifiable(focusGoals);
      _status = OnboardingStatus.completed;
      _awaitingRecords = false;
      _initialized = true;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'No se pudieron guardar tus preferencias: $e';
      notifyListeners();
      return false;
    }
  });

  /// Actualiza la silueta desde Ajustes sin alterar otros datos.
  Future<bool> setSilhouetteStyle(SilhouetteStyle style) =>
      _serialized(() async {
        try {
          _error = null;
          final ok = await _store.setString(_kSilhouette, style.name);
          if (!ok) {
            _error = 'No se pudo guardar la silueta en el dispositivo.';
            notifyListeners();
            return false;
          }
          _silhouetteStyle = style;
          notifyListeners();
          return true;
        } catch (e) {
          _error = 'No se pudo guardar la silueta: $e';
          notifyListeners();
          return false;
        }
      });

  Future<bool> _persistStatus(OnboardingStatus next) async {
    final wroteVersion = await _store.setInt(_kVersion, currentVersion);
    if (!wroteVersion) return false;
    return _store.setString(_kStatus, next.name);
  }
}
