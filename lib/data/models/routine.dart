import 'dart:convert';

/// Cómo se mide un ejercicio dentro de una rutina.
///
/// Las rutinas guardadas antes de la biblioteca no tienen este dato y se leen
/// como [repetitions], que es el único tipo que existía.
enum ExerciseTracking {
  /// Series de repeticiones (y peso opcional).
  repetitions,

  /// Series de una duración en segundos (planchas, posturas, intervalos).
  duration,

  /// Distancia en kilómetros, con duración opcional (caminar, correr).
  distance;

  /// Valor guardado en el JSON de la rutina.
  String get key => name;

  /// Lee el valor guardado; desconocido o ausente equivale a repeticiones.
  static ExerciseTracking parse(Object? value) => switch (value) {
    'duration' => ExerciseTracking.duration,
    'distance' => ExerciseTracking.distance,
    _ => ExerciseTracking.repetitions,
  };
}

/// Ejercicio dentro de una rutina (la prescripción elegida por el usuario).
///
/// No es el catálogo: guarda una copia del nombre y de los valores elegidos.
/// [catalogExerciseId] solo enlaza con la ficha de la biblioteca; si esa ficha
/// cambia o se retira, la rutina conserva sus valores.
class Exercise {
  /// Crea un ejercicio.
  ///
  /// Con [ExerciseTracking.duration] o [ExerciseTracking.distance], [reps]
  /// vale 0 porque no aplica.
  const Exercise({
    required this.name,
    required this.sets,
    required this.reps,
    this.weightKg,
    this.restSeconds,
    this.catalogExerciseId,
    this.tracking = ExerciseTracking.repetitions,
    this.durationSeconds,
    this.distanceKm,
  });

  final String name;
  final int sets;
  final int reps;
  final double? weightKg;
  final int? restSeconds;

  /// ID estable de la ficha de la biblioteca, si viene de ella.
  final String? catalogExerciseId;

  /// Tipo de medida.
  final ExerciseTracking tracking;

  /// Segundos por serie (duración) o duración opcional (distancia).
  final int? durationSeconds;

  /// Kilómetros por serie (distancia).
  final double? distanceKm;

  /// Copia con cambios.
  Exercise copyWith({
    String? name,
    int? sets,
    int? reps,
    double? weightKg,
    int? restSeconds,
    String? catalogExerciseId,
    ExerciseTracking? tracking,
    int? durationSeconds,
    double? distanceKm,
  }) => Exercise(
    name: name ?? this.name,
    sets: sets ?? this.sets,
    reps: reps ?? this.reps,
    weightKg: weightKg ?? this.weightKg,
    restSeconds: restSeconds ?? this.restSeconds,
    catalogExerciseId: catalogExerciseId ?? this.catalogExerciseId,
    tracking: tracking ?? this.tracking,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    distanceKm: distanceKm ?? this.distanceKm,
  );

  /// Serializa a JSON. Las claves históricas no cambian; las nuevas solo se
  /// escriben cuando tienen valor, así una rutina por repeticiones sin enlace
  /// al catálogo queda igual que antes.
  Map<String, Object?> toJson() => {
    'name': name,
    'sets': sets,
    'reps': reps,
    'weightKg': weightKg,
    'restSeconds': restSeconds,
    if (catalogExerciseId != null) 'catalogExerciseId': catalogExerciseId,
    if (tracking != ExerciseTracking.repetitions) 'tracking': tracking.key,
    if (durationSeconds != null) 'durationSeconds': durationSeconds,
    if (distanceKm != null) 'distanceKm': distanceKm,
  };

  /// Crea desde JSON, también desde rutinas anteriores sin los campos nuevos.
  factory Exercise.fromJson(Map<String, Object?> json) => Exercise(
    name: json['name'] as String,
    sets: (json['sets'] as num).toInt(),
    reps: (json['reps'] as num? ?? 0).toInt(),
    weightKg: (json['weightKg'] as num?)?.toDouble(),
    restSeconds: (json['restSeconds'] as num?)?.toInt(),
    catalogExerciseId: json['catalogExerciseId'] as String?,
    tracking: ExerciseTracking.parse(json['tracking']),
    durationSeconds: (json['durationSeconds'] as num?)?.toInt(),
    distanceKm: (json['distanceKm'] as num?)?.toDouble(),
  );

  @override
  bool operator ==(Object other) =>
      other is Exercise &&
      other.name == name &&
      other.sets == sets &&
      other.reps == reps &&
      other.weightKg == weightKg &&
      other.restSeconds == restSeconds &&
      other.catalogExerciseId == catalogExerciseId &&
      other.tracking == tracking &&
      other.durationSeconds == durationSeconds &&
      other.distanceKm == distanceKm;

  @override
  int get hashCode => Object.hash(
    name,
    sets,
    reps,
    weightKg,
    restSeconds,
    catalogExerciseId,
    tracking,
    durationSeconds,
    distanceKm,
  );
}

/// Rutina de entrenamiento (tabla `routines`).
class Routine {
  /// Crea una rutina.
  const Routine({
    this.id,
    required this.name,
    this.description = '',
    required this.category,
    required this.difficulty,
    required this.durationMinutes,
    required this.estimatedCalories,
    this.exercises = const [],
    this.isFavorite = false,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final String description;
  final String category;
  final String difficulty;
  final int durationMinutes;
  final int estimatedCalories;
  final List<Exercise> exercises;
  final bool isFavorite;
  final DateTime createdAt;

  /// Copia con cambios.
  Routine copyWith({
    int? id,
    String? name,
    String? description,
    String? category,
    String? difficulty,
    int? durationMinutes,
    int? estimatedCalories,
    List<Exercise>? exercises,
    bool? isFavorite,
    DateTime? createdAt,
  }) => Routine(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    category: category ?? this.category,
    difficulty: difficulty ?? this.difficulty,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    estimatedCalories: estimatedCalories ?? this.estimatedCalories,
    exercises: exercises ?? this.exercises,
    isFavorite: isFavorite ?? this.isFavorite,
    createdAt: createdAt ?? this.createdAt,
  );

  /// Mapa para SQLite.
  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'description': description,
    'category': category,
    'difficulty': difficulty,
    'duration_minutes': durationMinutes,
    'estimated_calories': estimatedCalories,
    'exercises': jsonEncode([for (final e in exercises) e.toJson()]),
    'is_favorite': isFavorite ? 1 : 0,
    'created_at': createdAt.millisecondsSinceEpoch,
  };

  /// Crea desde una fila de SQLite.
  factory Routine.fromMap(Map<String, Object?> map) {
    final raw = jsonDecode(map['exercises'] as String) as List<Object?>;
    return Routine(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: (map['description'] as String?) ?? '',
      category: map['category'] as String,
      difficulty: map['difficulty'] as String,
      durationMinutes: map['duration_minutes'] as int,
      estimatedCalories: map['estimated_calories'] as int,
      exercises: [
        for (final e in raw)
          Exercise.fromJson((e as Map).cast<String, Object?>()),
      ],
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }
}
