import 'package:flutter/foundation.dart';

import '../data/models/catalog_exercise.dart';
import '../data/models/exercise_filter.dart';
import '../data/repositories/exercise_catalog_repository.dart';

/// Biblioteca de ejercicios y plantillas, cargada una vez desde los assets.
///
/// Solo lee: crear o editar rutinas sigue pasando por `RoutineProvider`.
class ExerciseCatalogProvider extends ChangeNotifier {
  /// Crea el provider con su [repository].
  ExerciseCatalogProvider(this._repository);

  final ExerciseCatalogRepository _repository;
  ExerciseCatalog? _catalog;
  bool _isLoading = false;
  String? _error;

  /// Catálogo cargado, o null antes de cargar o si falló.
  ExerciseCatalog? get catalog => _catalog;

  /// Indica si está cargando.
  bool get isLoading => _isLoading;

  /// Último error de carga.
  String? get error => _error;

  /// Todos los ejercicios.
  List<CatalogExercise> get exercises => _catalog?.exercises ?? const [];

  /// Todas las plantillas.
  List<RoutineTemplate> get templates => _catalog?.templates ?? const [];

  /// Ejercicio por ID.
  CatalogExercise? byId(String id) => _catalog?.byId(id);

  /// Carga la biblioteca (idempotente salvo que [force] sea true).
  Future<void> load({bool force = false}) async {
    if (_isLoading || (_catalog != null && !force)) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _catalog = await _repository.load();
    } catch (e) {
      _error = 'No se pudo cargar la biblioteca de ejercicios: $e';
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Ejercicios que cumplen [filter], ordenados por relevancia.
  List<CatalogExercise> search(ExerciseFilter filter) =>
      ExerciseFilter.rank(exercises.where(filter.matches), filter.query);

  /// Plantillas de una modalidad (todas si es null).
  List<RoutineTemplate> templatesFor(String? modality) => modality == null
      ? templates
      : templates.where((t) => t.modality == modality).toList();

  /// Cantidad de ejercicios por modalidad.
  int countFor(String modality) =>
      exercises.where((e) => e.modalities.contains(modality)).length;
}
