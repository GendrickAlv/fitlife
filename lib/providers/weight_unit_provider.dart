import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/utils/weight_unit.dart';

/// Abstracción mínima de persistencia para [WeightUnitProvider].
abstract interface class WeightUnitStore {
  Future<String?> getString(String key);
  Future<bool> setString(String key, String value);
}

class _SharedPrefsWeightUnitStore implements WeightUnitStore {
  const _SharedPrefsWeightUnitStore();

  @override
  Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return prefs.getString(key);
  }

  @override
  Future<bool> setString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    bool saved;
    try {
      saved = await prefs.setString(key, value);
    } finally {
      await prefs.reload();
    }
    return saved && prefs.getString(key) == value;
  }
}

/// Estado observable independiente para la preferencia de unidad de peso (kg/lb).
///
/// Usa su propia clave en SharedPreferences para no acoplarse a la persistencia
/// del perfil de usuario. No confirma cambios en memoria si el guardado falla.
class WeightUnitProvider extends ChangeNotifier {
  WeightUnitProvider({WeightUnitStore? store})
    : _store = store ?? const _SharedPrefsWeightUnitStore();

  /// Clave independiente en SharedPreferences.
  static const String storageKey = 'fitlife_weight_unit';

  final WeightUnitStore _store;
  WeightUnit _unit = WeightUnit.kg;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;

  WeightUnit get unit => _unit;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Observa la unidad actual desde el árbol de providers (kg por defecto si
  /// no hay provider montado en pruebas aisladas).
  static WeightUnit watchOf(BuildContext context) {
    try {
      return context.watch<WeightUnitProvider>().unit;
    } on ProviderNotFoundException {
      return WeightUnit.kg;
    }
  }

  /// Lee la unidad actual sin suscribirse (kg por defecto si no hay provider).
  static WeightUnit readOf(BuildContext context) {
    try {
      return context.read<WeightUnitProvider>().unit;
    } on ProviderNotFoundException {
      return WeightUnit.kg;
    }
  }

  /// Carga la preferencia persistida (kg si no existe).
  Future<void> load() async {
    if (_isLoading || _isSaving) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final raw = await _store.getString(storageKey);
      _unit = WeightUnitX.fromStorage(raw);
    } catch (e) {
      _error = 'No se pudo cargar la unidad de peso.';
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Persiste la nueva unidad y solo la confirma en estado si el guardado
  /// devuelve true sin error.
  Future<bool> setUnit(WeightUnit next) async {
    if (_isLoading || _isSaving) return false;
    if (_unit == next && _error == null) return true;
    _isSaving = true;
    _error = null;
    try {
      final saved = await _store.setString(storageKey, next.storageKey);
      if (!saved) {
        _error = 'No se pudo guardar la unidad de peso.';
        return false;
      }
      _unit = next;
      return true;
    } catch (_) {
      _error = 'No se pudo guardar la unidad de peso.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
