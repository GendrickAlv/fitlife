import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../core/utils/date_utils.dart';
import '../data/models/step_record.dart';
import '../data/repositories/step_repository.dart';

/// Magnitud de aceleración (x, y, z) en m/s².
typedef AccelerationStream =
    Stream<({double x, double y, double z})> Function();

/// Contador de pasos con acelerómetro y detección de picos.
///
/// Cómo evita perder o duplicar pasos (D-11):
///
/// * Cada paso se asigna al día de **su propio instante**, de forma síncrona.
///   Así un paso de las 23:59:59 sigue siendo de ese día aunque se guarde
///   después de medianoche.
/// * Los pasos sin guardar viven en [_unsaved] como incrementos por día. Se
///   guardan sumándolos a la fila del día ([StepRepository.addSteps]), nunca
///   reemplazando el total, así un valor viejo no puede pisar uno nuevo.
/// * Solo hay un guardado del sensor a la vez; si se pide otro mientras tanto,
///   el que está en curso vuelve a guardar al terminar.
/// * Si un guardado falla, el incremento se conserva y se reintenta. Un
///   registro manual que falla no se aplica, así reintentarlo no duplica.
class StepProvider extends ChangeNotifier {
  /// Crea el provider. [accelerometer] y [clock] permiten inyectar fakes.
  StepProvider(
    this._repository, {
    AccelerationStream? accelerometer,
    DateTime Function()? clock,
    this.sensorTimeout = const Duration(seconds: 4),
    this.flushInterval = const Duration(seconds: 30),
  }) : _accelerometer = accelerometer ?? _defaultStream,
       _clock = clock ?? DateTime.now;

  /// Tiempo máximo de espera de una primera muestra real del sensor; si no
  /// llega (p. ej. web/escritorio sin acelerómetro) se marca como no soportado.
  final Duration sensorTimeout;

  /// Tiempo máximo entre guardados mientras se cuentan pasos. Se evalúa al
  /// llegar un paso (no hay temporizador), además de [persistEvery].
  final Duration flushInterval;

  /// Umbral de magnitud para detectar un paso (m/s²).
  static const double stepThreshold = 11.5;

  /// Umbral por debajo del cual se rearma el detector.
  static const double rearmThreshold = 10.5;

  /// Intervalo mínimo entre pasos.
  static const Duration minStepInterval = Duration(milliseconds: 300);

  /// Pasos entre persistencias automáticas.
  static const int persistEvery = 20;

  /// Máximo de pasos por registro manual.
  static const int maxManualSteps = 50000;

  final StepRepository _repository;
  final AccelerationStream _accelerometer;
  final DateTime Function() _clock;

  StreamSubscription<({double x, double y, double z})>? _sub;
  Timer? _watchdog;
  List<StepRecord> _history = const [];

  /// Pasos del sensor que todavía no están en SQLite, por día 'yyyy-MM-dd'.
  final Map<String, int> _unsaved = {};

  /// Pasos manuales que se están guardando ahora, por día (solo para mostrar).
  final Map<String, int> _manualSaving = {};

  Future<void>? _saving;
  bool _saveAgain = false;
  int _writes = 0;
  int _sinceLastPersist = 0;
  DateTime? _lastPersistAt;
  bool _isTracking = false;
  bool _isSupported = true;
  bool _isLoading = false;
  bool _armed = true;
  bool _disposed = false;
  DateTime? _lastStepAt;
  String? _loadError;
  String? _saveError;

  static Stream<({double x, double y, double z})> _defaultStream() =>
      accelerometerEventStream().map((e) => (x: e.x, y: e.y, z: e.z));

  /// Pasos de hoy (en vivo): guardados más pendientes de guardar.
  int get todaySteps => _stepsOfDay(DateUtilsX.dayKey(_clock()));

  /// Si se está escuchando el sensor.
  bool get isTracking => _isTracking;

  /// Si el dispositivo tiene acelerómetro utilizable.
  bool get isSupported => _isSupported;

  /// Indica si está cargando.
  bool get isLoading => _isLoading;

  /// Último error de guardado o, si no hay, de carga.
  String? get error => _saveError ?? _loadError;

  /// Historial persistido (día descendente).
  List<StepRecord> get history => _history;

  /// Suma de pasos en `[from, to)` incluyendo los pasos aún sin guardar.
  int stepsInRange(DateTime from, DateTime to) {
    final fromKey = DateUtilsX.dayKey(from);
    final toKey = DateUtilsX.dayKey(to);
    bool inRange(String day) =>
        day.compareTo(fromKey) >= 0 && day.compareTo(toKey) < 0;
    var total = 0;
    for (final r in _history) {
      if (inRange(r.day)) total += r.steps;
    }
    for (final pending in [_unsaved, _manualSaving]) {
      pending.forEach((day, steps) {
        if (inRange(day)) total += steps;
      });
    }
    return total;
  }

  int _stepsOfDay(String day) {
    var saved = 0;
    for (final r in _history) {
      if (r.day == day) saved = r.steps;
    }
    return saved + (_unsaved[day] ?? 0) + (_manualSaving[day] ?? 0);
  }

  /// Carga el historial. Primero guarda lo pendiente, así recargar durante el
  /// conteo no descarta pasos.
  Future<void> load() async {
    _isLoading = true;
    _loadError = null;
    _notify();
    await _persist();
    try {
      // Si se guardó algo mientras se leía, se vuelve a leer (máx. 3 veces)
      // para no mostrar un total anterior a ese guardado.
      for (var i = 0; i < 3; i++) {
        final writes = _writes;
        final history = await _repository.getAll();
        _history = history;
        if (writes == _writes) break;
      }
    } catch (e) {
      _loadError = 'No se pudieron cargar los pasos: $e';
    }
    _isLoading = false;
    _notify();
  }

  /// Empieza a contar pasos.
  Future<void> start() async {
    if (_isTracking) return;
    try {
      _armed = true;
      _lastStepAt = null;
      _lastPersistAt = _clock();
      _sinceLastPersist = 0;
      _sub = _accelerometer().listen(
        _onEvent,
        onError: (Object e) {
          _cancelWatchdog();
          _isSupported = false;
          _isTracking = false;
          _sub?.cancel();
          _sub = null;
          unawaited(_persist());
          _notify();
        },
        cancelOnError: true,
      );
      _isTracking = true;
      _isSupported = true;
      _watchdog?.cancel();
      _watchdog = Timer(sensorTimeout, _onSensorTimeout);
    } catch (_) {
      _isSupported = false;
      _isTracking = false;
    }
    _notify();
  }

  /// Detiene el conteo y guarda lo pendiente.
  Future<void> stop() async {
    _cancelWatchdog();
    await _sub?.cancel();
    _sub = null;
    _isTracking = false;
    _notify();
    await _persist();
    _notify();
  }

  /// Guarda ahora los pasos pendientes (p. ej. al pasar la app a segundo plano).
  Future<void> flush() => _persist();

  /// Suma [count] pasos manuales al día de hoy. Devuelve `true` solo si
  /// quedaron guardados. Si falla, no se aplica nada y se puede reintentar sin
  /// riesgo de duplicar. Los pasos manuales y los del sensor se suman: no hay
  /// forma de saber si coinciden, por eso la pantalla pide agregar solo los
  /// que el sensor no contó.
  Future<bool> addManualSteps(int count) async {
    if (count < 1 || count > maxManualSteps) return false;
    final day = DateUtilsX.dayKey(_clock());
    _manualSaving[day] = (_manualSaving[day] ?? 0) + count;
    _notify();
    var saved = false;
    try {
      await _repository.addSteps(day, count);
      saved = true;
    } catch (e) {
      _saveError = 'No se pudieron guardar los pasos: $e';
    }
    // Sin esperas desde aquí: el total nunca cuenta estos pasos dos veces.
    final left = (_manualSaving[day] ?? 0) - count;
    if (left > 0) {
      _manualSaving[day] = left;
    } else {
      _manualSaving.remove(day);
    }
    if (saved) {
      _addSaved(day, count);
      _saveError = null;
    }
    _notify();
    return saved;
  }

  void _cancelWatchdog() {
    _watchdog?.cancel();
    _watchdog = null;
  }

  /// No llegó ninguna muestra real: no hay acelerómetro utilizable.
  void _onSensorTimeout() {
    _watchdog = null;
    _sub?.cancel();
    _sub = null;
    _isTracking = false;
    _isSupported = false;
    _notify();
  }

  void _onEvent(({double x, double y, double z}) e) {
    if (!_isTracking) return;
    // (0, 0, 0) lo emite sensors_plus al fallar la construcción: no es dato.
    if (e.x == 0 && e.y == 0 && e.z == 0) return;
    _cancelWatchdog();
    final magnitude = math.sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
    if (magnitude < rearmThreshold) {
      _armed = true;
      return;
    }
    if (!_armed || magnitude < stepThreshold) return;
    final now = _clock();
    final last = _lastStepAt;
    if (last != null && now.difference(last) < minStepInterval) return;
    _armed = false;
    _lastStepAt = now;
    _registerStep(now);
  }

  /// Registra un paso en el día de [at]. Es síncrono: el paso queda contado
  /// antes de cualquier espera, así ningún `stop()` ni guardado lo pierde.
  void _registerStep(DateTime at) {
    final day = DateUtilsX.dayKey(at);
    _unsaved[day] = (_unsaved[day] ?? 0) + 1;
    _sinceLastPersist++;
    final lastPersist = _lastPersistAt;
    final due =
        _sinceLastPersist >= persistEvery ||
        (lastPersist != null && at.difference(lastPersist) >= flushInterval);
    if (due) unawaited(_persist());
    _notify();
  }

  /// Guarda los pasos pendientes del sensor. Si ya hay un guardado en curso,
  /// le pide repetir al terminar y devuelve ese mismo guardado.
  Future<void> _persist() {
    final running = _saving;
    if (running != null) {
      _saveAgain = true;
      return running;
    }
    _sinceLastPersist = 0;
    _lastPersistAt = _clock();
    if (_unsaved.isEmpty) return Future<void>.value();
    final saving = _saveLoop();
    _saving = saving;
    return saving;
  }

  Future<void> _saveLoop() async {
    try {
      var ok = true;
      do {
        _saveAgain = false;
        ok = await _saveOnce();
      } while (ok && _saveAgain && _unsaved.isNotEmpty);
    } finally {
      _saving = null;
    }
  }

  /// Guarda cada incremento pendiente. Un fallo conserva el incremento de ese
  /// día para el siguiente intento y no impide guardar los demás días.
  Future<bool> _saveOnce() async {
    var failed = false;
    for (final day in _unsaved.keys.toList()) {
      final delta = _unsaved[day] ?? 0;
      if (delta <= 0) {
        _unsaved.remove(day);
        continue;
      }
      try {
        await _repository.addSteps(day, delta);
        // Pueden haber llegado pasos nuevos durante la espera: se resta lo
        // guardado en vez de borrar el contador.
        final left = (_unsaved[day] ?? 0) - delta;
        if (left > 0) {
          _unsaved[day] = left;
        } else {
          _unsaved.remove(day);
        }
        _addSaved(day, delta);
      } catch (e) {
        failed = true;
        _saveError = 'No se pudieron guardar los pasos: $e';
      }
    }
    if (!failed) _saveError = null;
    _notify();
    return !failed;
  }

  /// Suma en memoria [delta] pasos ya guardados al día [day].
  void _addSaved(String day, int delta) {
    _writes++;
    final list = [..._history];
    final index = list.indexWhere((r) => r.day == day);
    if (index >= 0) {
      list[index] = list[index].copyWith(steps: list[index].steps + delta);
    } else {
      list
        ..add(StepRecord(day: day, steps: delta))
        ..sort((a, b) => b.day.compareTo(a.day));
    }
    _history = list;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelWatchdog();
    _sub?.cancel();
    super.dispose();
  }
}
