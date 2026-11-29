import '../../core/training_facets.dart';
import 'catalog_exercise.dart';

/// Filtros de la biblioteca. Inmutable para que la pantalla los conserve al
/// abrir una ficha y volver.
class ExerciseFilter {
  const ExerciseFilter({
    this.query = '',
    this.modality,
    this.muscleGroup,
    this.bodyRegion,
    this.equipment = const {},
    this.location,
    this.difficulty,
    this.impact,
  });

  /// Texto libre (nombre o sinónimo).
  final String query;

  /// ID de modalidad, o null para todas.
  final String? modality;

  /// Grupo de [TrainingFacets.muscleGroups].
  final String? muscleGroup;

  /// Zona de [TrainingFacets.bodyRegions].
  final String? bodyRegion;

  /// Opciones de [TrainingFacets.equipmentFilters]; coincide con cualquiera.
  final Set<String> equipment;

  /// Entorno de [TrainingFacets.locations].
  final String? location;

  /// Dificultad de [TrainingFacets.difficulties].
  final String? difficulty;

  /// `low_impact` o `high_impact`.
  final String? impact;

  /// Cantidad de filtros activos, sin contar texto ni modalidad.
  int get activeCount =>
      (muscleGroup == null ? 0 : 1) +
      (bodyRegion == null ? 0 : 1) +
      equipment.length +
      (location == null ? 0 : 1) +
      (difficulty == null ? 0 : 1) +
      (impact == null ? 0 : 1);

  /// Hay filtros o texto que restringen la lista.
  bool get isRestricted => activeCount > 0 || query.trim().isNotEmpty;

  /// Copia con cambios. Los `clear*` permiten volver a null.
  ExerciseFilter copyWith({
    String? query,
    String? modality,
    String? muscleGroup,
    String? bodyRegion,
    Set<String>? equipment,
    String? location,
    String? difficulty,
    String? impact,
    bool clearModality = false,
    bool clearMuscleGroup = false,
    bool clearBodyRegion = false,
    bool clearLocation = false,
    bool clearDifficulty = false,
    bool clearImpact = false,
  }) => ExerciseFilter(
    query: query ?? this.query,
    modality: clearModality ? null : modality ?? this.modality,
    muscleGroup: clearMuscleGroup ? null : muscleGroup ?? this.muscleGroup,
    bodyRegion: clearBodyRegion ? null : bodyRegion ?? this.bodyRegion,
    equipment: equipment ?? this.equipment,
    location: clearLocation ? null : location ?? this.location,
    difficulty: clearDifficulty ? null : difficulty ?? this.difficulty,
    impact: clearImpact ? null : impact ?? this.impact,
  );

  /// Mismo texto y modalidad, sin el resto de filtros.
  ExerciseFilter cleared() => ExerciseFilter(modality: modality);

  /// Si [e] cumple todos los filtros.
  bool matches(CatalogExercise e) {
    if (modality != null && !e.modalities.contains(modality)) return false;
    if (muscleGroup != null) {
      if (muscleGroup == 'full_body') {
        if (!e.bodyRegions.contains('full_body')) return false;
      } else {
        final group = TrainingFacets.muscleGroups[muscleGroup]?.$2 ?? const {};
        if (!e.primaryMuscles.any(group.contains)) return false;
      }
    }
    if (bodyRegion != null && !e.bodyRegions.contains(bodyRegion)) {
      return false;
    }
    if (equipment.isNotEmpty) {
      final ok = equipment.any(
        (f) => f == 'none' ? e.needsNoEquipment : e.equipment.contains(f),
      );
      if (!ok) return false;
    }
    if (location != null && !e.locations.contains(location)) return false;
    if (difficulty != null && e.difficulty != difficulty) return false;
    if (impact != null && !e.tags.contains(impact)) return false;
    return matchesQuery(e, query);
  }

  /// Búsqueda por nombre y sinónimos, sin mayúsculas ni tildes. Cada palabra
  /// del texto debe aparecer en el nombre o en un mismo sinónimo.
  static bool matchesQuery(CatalogExercise e, String query) {
    final q = normalizeSearch(query);
    if (q.isEmpty) return true;
    final words = q.split(' ');
    for (final candidate in [e.name, ...e.aliases]) {
      final text = normalizeSearch(candidate);
      if (words.every(text.contains)) return true;
    }
    return false;
  }

  /// Ordena resultados: coincidencia al inicio del nombre primero.
  static List<CatalogExercise> rank(
    Iterable<CatalogExercise> items,
    String query,
  ) {
    final q = normalizeSearch(query);
    final list = items.toList();
    int score(CatalogExercise e) {
      if (q.isEmpty) return 0;
      final name = normalizeSearch(e.name);
      if (name == q) return 0;
      if (name.startsWith(q)) return 1;
      if (e.aliases.any((a) => normalizeSearch(a) == q)) return 2;
      if (name.contains(q)) return 3;
      return 4;
    }

    list.sort((a, b) {
      final s = score(a).compareTo(score(b));
      return s != 0
          ? s
          : normalizeSearch(a.name).compareTo(normalizeSearch(b.name));
    });
    return list;
  }
}
