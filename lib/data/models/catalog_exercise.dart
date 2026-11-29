import '../../core/training_facets.dart';
import 'routine.dart';

List<String> _strings(Object? value) => [
  for (final v in (value as List<Object?>? ?? const [])) v as String,
];

/// Fuente consultada para redactar fichas del catálogo.
class CatalogSource {
  const CatalogSource({
    required this.id,
    required this.organization,
    required this.title,
    required this.url,
    required this.accessed,
    required this.supports,
  });

  final String id;
  final String organization;
  final String title;
  final String url;
  final String accessed;
  final String supports;

  factory CatalogSource.fromJson(Map<String, Object?> json) => CatalogSource(
    id: json['id'] as String,
    organization: json['organization'] as String,
    title: json['title'] as String,
    url: json['url'] as String,
    accessed: json['accessed'] as String,
    supports: json['supports'] as String? ?? '',
  );
}

/// Valores sugeridos (editables) para añadir el ejercicio a una rutina.
class ExerciseSuggestion {
  const ExerciseSuggestion({
    required this.sets,
    this.reps,
    this.seconds,
    this.distanceKm,
    this.restSeconds,
  });

  final int sets;
  final int? reps;
  final int? seconds;
  final double? distanceKm;
  final int? restSeconds;

  factory ExerciseSuggestion.fromJson(Map<String, Object?> json) =>
      ExerciseSuggestion(
        sets: (json['sets'] as num).toInt(),
        reps: (json['reps'] as num?)?.toInt(),
        seconds: (json['seconds'] as num?)?.toInt(),
        distanceKm: (json['distanceKm'] as num?)?.toDouble(),
        restSeconds: (json['restSeconds'] as num?)?.toInt(),
      );
}

/// Demostración animada de un ejercicio (de `media_manifest.json`).
class ExerciseMedia {
  const ExerciseMedia({
    required this.video,
    required this.poster,
    required this.durationSeconds,
    required this.view,
    required this.renderer,
    required this.reviewStatus,
    required this.bytes,
  });

  /// Ruta del MP4 dentro de los assets.
  final String video;

  /// Ruta del póster JPG.
  final String poster;
  final double durationSeconds;

  /// `side` (lateral) o `front` (frontal).
  final String view;
  final String renderer;
  final String reviewStatus;
  final int bytes;

  factory ExerciseMedia.fromJson(Map<String, Object?> json) => ExerciseMedia(
    video: json['video'] as String,
    poster: json['poster'] as String,
    durationSeconds: (json['durationSeconds'] as num).toDouble(),
    view: json['view'] as String? ?? 'side',
    renderer: json['renderer'] as String? ?? '',
    reviewStatus: json['reviewStatus'] as String? ?? 'pending_review',
    bytes: (json['bytes'] as num?)?.toInt() ?? 0,
  );
}

/// Ejercicio canónico de la biblioteca (solo lectura, viene de los assets).
class CatalogExercise {
  const CatalogExercise({
    required this.id,
    required this.name,
    required this.aliases,
    required this.modalities,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.bodyRegions,
    required this.equipment,
    required this.locations,
    required this.difficulty,
    required this.tags,
    required this.tracking,
    required this.suggested,
    required this.instructions,
    required this.commonMistakes,
    required this.sources,
    required this.reviewStatus,
    this.media,
  });

  final String id;
  final String name;
  final List<String> aliases;
  final List<String> modalities;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final List<String> bodyRegions;
  final List<String> equipment;
  final List<String> locations;
  final String difficulty;
  final List<String> tags;
  final ExerciseTracking tracking;
  final ExerciseSuggestion suggested;
  final List<String> instructions;
  final List<String> commonMistakes;
  final List<String> sources;
  final String reviewStatus;

  /// Demostración, si existe un clip renderizado.
  final ExerciseMedia? media;

  /// No requiere material más allá de una esterilla.
  bool get needsNoEquipment =>
      equipment.every(TrainingFacets.noEquipment.contains);

  factory CatalogExercise.fromJson(
    Map<String, Object?> json, {
    ExerciseMedia? media,
  }) => CatalogExercise(
    id: json['id'] as String,
    name: json['name'] as String,
    aliases: _strings(json['aliases']),
    modalities: _strings(json['modalities']),
    primaryMuscles: _strings(json['primaryMuscles']),
    secondaryMuscles: _strings(json['secondaryMuscles']),
    bodyRegions: _strings(json['bodyRegions']),
    equipment: _strings(json['equipment']),
    locations: _strings(json['locations']),
    difficulty: json['difficulty'] as String,
    tags: _strings(json['tags']),
    tracking: _tracking(json['trackingType']),
    suggested: ExerciseSuggestion.fromJson(
      (json['suggested'] as Map).cast<String, Object?>(),
    ),
    instructions: _strings(json['instructions']),
    commonMistakes: _strings(json['commonMistakes']),
    sources: _strings(json['sources']),
    reviewStatus: json['reviewStatus'] as String? ?? 'draft',
    media: media,
  );

  static ExerciseTracking _tracking(Object? value) => switch (value) {
    'repetitions' => ExerciseTracking.repetitions,
    'duration' => ExerciseTracking.duration,
    'distance' => ExerciseTracking.distance,
    _ => throw FormatException('trackingType desconocido: $value'),
  };

  /// Entrada de rutina con los valores sugeridos (el usuario puede cambiarlos).
  Exercise toRoutineExercise() => Exercise(
    name: name,
    sets: suggested.sets,
    reps: tracking == ExerciseTracking.repetitions ? suggested.reps ?? 10 : 0,
    restSeconds: suggested.restSeconds,
    catalogExerciseId: id,
    tracking: tracking,
    durationSeconds: switch (tracking) {
      ExerciseTracking.duration => suggested.seconds ?? 30,
      ExerciseTracking.distance => suggested.seconds,
      ExerciseTracking.repetitions => null,
    },
    distanceKm: tracking == ExerciseTracking.distance
        ? suggested.distanceKm ?? 1
        : null,
  );
}

/// Ejercicio de una plantilla con sus valores iniciales.
class TemplateExercise {
  const TemplateExercise({
    required this.exerciseId,
    required this.sets,
    this.reps,
    this.seconds,
    this.distanceKm,
    this.restSeconds,
  });

  final String exerciseId;
  final int sets;
  final int? reps;
  final int? seconds;
  final double? distanceKm;
  final int? restSeconds;

  factory TemplateExercise.fromJson(Map<String, Object?> json) =>
      TemplateExercise(
        exerciseId: json['exerciseId'] as String,
        sets: (json['sets'] as num).toInt(),
        reps: (json['reps'] as num?)?.toInt(),
        seconds: (json['seconds'] as num?)?.toInt(),
        distanceKm: (json['distanceKm'] as num?)?.toDouble(),
        restSeconds: (json['restSeconds'] as num?)?.toInt(),
      );
}

/// Rutina de ejemplo que se puede copiar como rutina propia.
class RoutineTemplate {
  const RoutineTemplate({
    required this.id,
    required this.name,
    required this.modality,
    required this.routineCategory,
    required this.difficulty,
    required this.equipment,
    required this.locations,
    required this.estimatedMinutes,
    required this.description,
    required this.exercises,
  });

  final String id;
  final String name;
  final String modality;
  final String routineCategory;
  final String difficulty;
  final List<String> equipment;
  final List<String> locations;
  final int estimatedMinutes;
  final String description;
  final List<TemplateExercise> exercises;

  factory RoutineTemplate.fromJson(Map<String, Object?> json) =>
      RoutineTemplate(
        id: json['id'] as String,
        name: json['name'] as String,
        modality: json['modality'] as String,
        routineCategory: json['routineCategory'] as String,
        difficulty: json['difficulty'] as String,
        equipment: _strings(json['equipment']),
        locations: _strings(json['locations']),
        estimatedMinutes: (json['estimatedMinutes'] as num).toInt(),
        description: json['description'] as String? ?? '',
        exercises: [
          for (final e in json['exercises'] as List<Object?>)
            TemplateExercise.fromJson((e as Map).cast<String, Object?>()),
        ],
      );

  /// Borrador independiente para el formulario de rutina (aún sin guardar).
  ///
  /// Copiar no escribe nada: la rutina se crea solo si el usuario confirma.
  /// Las calorías quedan en 0 porque la plantilla no las estima.
  Routine toDraft(ExerciseCatalog catalog, {DateTime? now}) => Routine(
    name: name,
    description: description,
    category: routineCategory,
    difficulty:
        TrainingFacets.routineDifficultyFor[difficulty] ?? 'Principiante',
    durationMinutes: estimatedMinutes,
    estimatedCalories: 0,
    exercises: [
      for (final t in exercises)
        if (catalog.byId(t.exerciseId) case final ex?)
          Exercise(
            name: ex.name,
            sets: t.sets,
            reps: ex.tracking == ExerciseTracking.repetitions ? t.reps ?? 0 : 0,
            restSeconds: t.restSeconds,
            catalogExerciseId: ex.id,
            tracking: ex.tracking,
            durationSeconds: ex.tracking == ExerciseTracking.repetitions
                ? null
                : t.seconds,
            distanceKm: ex.tracking == ExerciseTracking.distance
                ? t.distanceKm
                : null,
          ),
    ],
    createdAt: now ?? DateTime.now(),
  );
}

/// Catálogo completo cargado desde los assets.
class ExerciseCatalog {
  ExerciseCatalog({
    required this.schemaVersion,
    required this.catalogVersion,
    required this.sources,
    required this.exercises,
    required this.templates,
  }) : _byId = {for (final e in exercises) e.id: e};

  final int schemaVersion;
  final String catalogVersion;
  final List<CatalogSource> sources;
  final List<CatalogExercise> exercises;
  final List<RoutineTemplate> templates;
  final Map<String, CatalogExercise> _byId;

  /// Versión de esquema que esta app sabe leer.
  static const supportedSchema = 1;

  /// Ejercicio por ID, o null si no existe (p. ej. una ficha retirada).
  CatalogExercise? byId(String id) => _byId[id];

  /// Une catálogo, plantillas y manifiesto de medios.
  factory ExerciseCatalog.fromJson({
    required Map<String, Object?> catalog,
    required Map<String, Object?> templates,
    Map<String, Object?>? manifest,
  }) {
    final schema = (catalog['schemaVersion'] as num).toInt();
    if (schema > supportedSchema) {
      throw FormatException('Versión de catálogo no compatible: $schema');
    }
    final mediaJson =
        (manifest?['media'] as Map?)?.cast<String, Object?>() ?? const {};
    final media = <String, ExerciseMedia>{
      for (final entry in mediaJson.entries)
        if ((entry.value as Map)['status'] == 'rendered')
          entry.key: ExerciseMedia.fromJson(
            (entry.value as Map).cast<String, Object?>(),
          ),
    };
    return ExerciseCatalog(
      schemaVersion: schema,
      catalogVersion: catalog['catalogVersion'] as String? ?? '',
      sources: [
        for (final s in catalog['sources'] as List<Object?>)
          CatalogSource.fromJson((s as Map).cast<String, Object?>()),
      ],
      exercises: [
        for (final e in catalog['exercises'] as List<Object?>)
          CatalogExercise.fromJson(
            (e as Map).cast<String, Object?>(),
            media: media[(e)['id']],
          ),
      ],
      templates: [
        for (final t in templates['templates'] as List<Object?>)
          RoutineTemplate.fromJson((t as Map).cast<String, Object?>()),
      ],
    );
  }

  /// Comprueba la coherencia del catálogo. Devuelve una lista de problemas
  /// legibles (vacía si todo es válido). Lo usan las pruebas y el build.
  List<String> validate({Set<String> mediaIdsDeclared = const {}}) {
    final issues = <String>[];
    final ids = <String>{};
    final names = <String, String>{};
    final sourceIds = {for (final s in sources) s.id};
    final usedSources = <String>{};
    bool known(Map<String, String> table, Iterable<String> values) =>
        values.every(table.containsKey);

    for (final e in exercises) {
      final where = e.id;
      if (!ids.add(e.id)) issues.add('$where: ID duplicado');
      if (!RegExp(r'^[a-z]+(_[a-z0-9]+)+$').hasMatch(e.id)) {
        issues.add('$where: ID con formato no válido');
      }
      final key = normalizeSearch(e.name);
      if (names.containsKey(key)) {
        issues.add('$where: nombre repetido con ${names[key]}');
      }
      names[key] = e.id;
      if (e.modalities.isEmpty ||
          !known(TrainingFacets.modalities, e.modalities)) {
        issues.add('$where: modalidad desconocida o vacía');
      }
      if (!known(TrainingFacets.muscles, e.primaryMuscles) ||
          !known(TrainingFacets.muscles, e.secondaryMuscles)) {
        issues.add('$where: músculo desconocido');
      }
      if (e.primaryMuscles
          .toSet()
          .intersection(e.secondaryMuscles.toSet())
          .isNotEmpty) {
        issues.add('$where: músculo principal y secundario a la vez');
      }
      final needsMuscles = e.modalities.any(
        (m) => m == 'strength' || m == 'calisthenics' || m == 'hiit',
      );
      if (needsMuscles && e.primaryMuscles.isEmpty) {
        issues.add('$where: falta músculo principal');
      }
      if (!known(TrainingFacets.bodyRegions, e.bodyRegions)) {
        issues.add('$where: zona corporal desconocida');
      }
      if (e.equipment.isEmpty ||
          !known(TrainingFacets.equipment, e.equipment)) {
        issues.add('$where: equipo desconocido o vacío');
      }
      if (e.locations.isEmpty ||
          !known(TrainingFacets.locations, e.locations)) {
        issues.add('$where: entorno desconocido o vacío');
      }
      if (!TrainingFacets.difficulties.containsKey(e.difficulty)) {
        issues.add('$where: dificultad desconocida');
      }
      if (!known(TrainingFacets.tags, e.tags)) {
        issues.add('$where: etiqueta desconocida');
      }
      issues.addAll(
        _checkValues(
          where,
          e.tracking,
          e.suggested.sets,
          e.suggested.reps,
          e.suggested.seconds,
          e.suggested.distanceKm,
          e.suggested.restSeconds,
        ),
      );
      if (e.instructions.length < 2) issues.add('$where: faltan instrucciones');
      if (e.sources.isEmpty) issues.add('$where: sin fuentes');
      for (final s in e.sources) {
        usedSources.add(s);
        if (!sourceIds.contains(s)) issues.add('$where: fuente $s inexistente');
      }
    }
    for (final s in sourceIds.difference(usedSources)) {
      issues.add('fuente $s sin uso');
    }
    for (final id in mediaIdsDeclared) {
      if (!ids.contains(id)) issues.add('medio $id sin ficha');
    }
    final templateIds = <String>{};
    for (final t in templates) {
      final where = t.id;
      if (!templateIds.add(t.id)) issues.add('$where: plantilla duplicada');
      if (!TrainingFacets.modalities.containsKey(t.modality)) {
        issues.add('$where: modalidad desconocida');
      }
      if (!const [
        'Fuerza',
        'Cardio',
        'HIIT',
        'Flexibilidad',
        'Yoga',
        'Deporte',
        'Otro',
      ].contains(t.routineCategory)) {
        issues.add('$where: categoría de rutina no admitida');
      }
      if (t.estimatedMinutes < 1 || t.estimatedMinutes > 300) {
        issues.add('$where: duración fuera de 1–300 min');
      }
      if (t.exercises.isEmpty) issues.add('$where: sin ejercicios');
      for (final te in t.exercises) {
        final ex = byId(te.exerciseId);
        if (ex == null) {
          issues.add('$where: ejercicio ${te.exerciseId} inexistente');
          continue;
        }
        issues.addAll(
          _checkValues(
            '$where/${te.exerciseId}',
            ex.tracking,
            te.sets,
            te.reps,
            te.seconds,
            te.distanceKm,
            te.restSeconds,
          ),
        );
      }
    }
    return issues;
  }

  /// Mismos rangos que el formulario de ejercicio.
  static List<String> _checkValues(
    String where,
    ExerciseTracking tracking,
    int sets,
    int? reps,
    int? seconds,
    double? km,
    int? rest,
  ) {
    final out = <String>[];
    if (sets < 1 || sets > 20) out.add('$where: series fuera de 1–20');
    if (rest != null && (rest < 0 || rest > 600)) {
      out.add('$where: descanso fuera de 0–600 s');
    }
    switch (tracking) {
      case ExerciseTracking.repetitions:
        if (reps == null || reps < 1 || reps > 100) {
          out.add('$where: repeticiones fuera de 1–100');
        }
      case ExerciseTracking.duration:
        if (seconds == null || seconds < 5 || seconds > 3600) {
          out.add('$where: segundos fuera de 5–3600');
        }
      case ExerciseTracking.distance:
        if (km == null || km < 0.1 || km > 100) {
          out.add('$where: distancia fuera de 0,1–100 km');
        }
    }
    return out;
  }
}

/// Normaliza texto para buscar sin distinguir mayúsculas, tildes ni guiones.
String normalizeSearch(String input) {
  const from = 'áàäâãéèëêíìïîóòöôõúùüûñç';
  const to = 'aaaaaeeeeiiiiooooouuuunc';
  final lower = input.toLowerCase();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final ch = String.fromCharCode(rune);
    final i = from.indexOf(ch);
    buffer.write(i >= 0 ? to[i] : ch);
  }
  return buffer
      .toString()
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ');
}
