import 'package:material_ui/material_ui.dart';

/// Vocabulario controlado de la biblioteca de ejercicios.
///
/// Los IDs son los valores de `assets/exercises/catalog.json`; las etiquetas
/// son el texto visible. Modalidad, músculo, equipo y entorno son facetas
/// independientes: «Pecho» no es una modalidad y «Gimnasio» no es un músculo.
class TrainingFacets {
  const TrainingFacets._();

  /// Modalidades en el orden de la pantalla Explorar.
  static const modalities = <String, String>{
    'strength': 'Fuerza',
    'hiit': 'HIIT',
    'yoga': 'Yoga',
    'calisthenics': 'Calistenia',
    'cardio': 'Cardio',
    'mobility': 'Movilidad',
  };

  /// Categoría persistida de rutina para cada modalidad.
  ///
  /// La tabla `routines` conserva las categorías históricas, así que
  /// Calistenia se guarda como Fuerza y Movilidad como Flexibilidad.
  static const routineCategoryFor = <String, String>{
    'strength': 'Fuerza',
    'calisthenics': 'Fuerza',
    'hiit': 'HIIT',
    'yoga': 'Yoga',
    'mobility': 'Flexibilidad',
    'cardio': 'Cardio',
  };

  /// Músculos (IDs normalizados) y su nombre visible.
  static const muscles = <String, String>{
    'chest': 'Pecho',
    'lats': 'Dorsales',
    'upper_back': 'Espalda alta',
    'lower_back': 'Zona lumbar',
    'anterior_deltoid': 'Hombro anterior',
    'lateral_deltoid': 'Hombro lateral',
    'posterior_deltoid': 'Hombro posterior',
    'biceps': 'Bíceps',
    'triceps': 'Tríceps',
    'forearms': 'Antebrazos',
    'abs': 'Abdomen',
    'obliques': 'Oblicuos',
    'glutes': 'Glúteos',
    'quadriceps': 'Cuádriceps',
    'hamstrings': 'Isquiotibiales',
    'calves': 'Pantorrillas',
    'hip_flexors': 'Flexores de cadera',
    'adductors': 'Aductores',
  };

  /// Grupos del filtro muscular → músculos principales que incluye.
  /// `full_body` se resuelve por zona corporal, no por músculo.
  static const muscleGroups = <String, (String, Set<String>)>{
    'chest': ('Pecho', {'chest'}),
    'back': ('Espalda', {'lats', 'upper_back', 'lower_back'}),
    'shoulders': (
      'Hombros',
      {'anterior_deltoid', 'lateral_deltoid', 'posterior_deltoid'},
    ),
    'biceps': ('Bíceps', {'biceps'}),
    'triceps': ('Tríceps', {'triceps'}),
    'forearms': ('Antebrazos', {'forearms'}),
    'core': ('Abdomen y core', {'abs', 'obliques'}),
    'glutes': ('Glúteos', {'glutes'}),
    'quadriceps': ('Cuádriceps', {'quadriceps'}),
    'hamstrings': ('Isquiotibiales', {'hamstrings'}),
    'calves': ('Pantorrillas', {'calves'}),
    'full_body': ('Cuerpo completo', {}),
  };

  /// Zonas corporales (útiles en yoga, movilidad y cardio).
  static const bodyRegions = <String, String>{
    'upper_body': 'Tren superior',
    'lower_body': 'Tren inferior',
    'core': 'Core',
    'full_body': 'Cuerpo completo',
    'spine': 'Columna',
    'hips': 'Caderas',
    'shoulders': 'Hombros',
    'ankles': 'Tobillos',
  };

  /// Equipo requerido.
  static const equipment = <String, String>{
    'bodyweight': 'Peso corporal',
    'mat': 'Esterilla',
    'dumbbell': 'Mancuernas',
    'barbell': 'Barra',
    'kettlebell': 'Pesa rusa',
    'machine': 'Máquina',
    'cable': 'Polea',
    'band': 'Banda elástica',
    'bench': 'Banco',
    'pullup_bar': 'Barra de dominadas',
    'box': 'Cajón o escalón',
    'jump_rope': 'Cuerda',
    'bicycle': 'Bicicleta',
    'cardio_machine': 'Máquina de cardio',
  };

  /// Equipo que no exige material específico.
  static const noEquipment = {'bodyweight', 'mat'};

  /// Opciones del filtro de equipo (orden visible). `none` = sin equipo.
  static const equipmentFilters = <String, String>{
    'none': 'Sin equipo',
    'dumbbell': 'Mancuernas',
    'barbell': 'Barra',
    'machine': 'Máquina',
    'cable': 'Polea',
    'band': 'Banda',
    'kettlebell': 'Pesa rusa',
    'pullup_bar': 'Barra de dominadas',
    'bicycle': 'Bicicleta',
    'cardio_machine': 'Máquina de cardio',
  };

  /// Entornos.
  static const locations = <String, String>{
    'home': 'Casa',
    'gym': 'Gimnasio',
    'outdoor': 'Exterior',
  };

  /// Dificultad orientativa.
  static const difficulties = <String, String>{
    'beginner': 'Principiante',
    'intermediate': 'Intermedio',
    'advanced': 'Avanzado',
  };

  /// Nivel persistido de rutina para cada dificultad del catálogo.
  static const routineDifficultyFor = <String, String>{
    'beginner': 'Principiante',
    'intermediate': 'Intermedio',
    'advanced': 'Avanzado',
  };

  /// Etiquetas descriptivas.
  static const tags = <String, String>{
    'low_impact': 'Bajo impacto',
    'high_impact': 'Alto impacto',
    'balance': 'Equilibrio',
    'standing': 'De pie',
    'floor': 'En el suelo',
    'seated': 'Sentado',
    'stretch': 'Estiramiento',
    'unilateral': 'Unilateral',
    'isometric': 'Isométrico',
  };

  /// Icono de cada modalidad (familia Material existente).
  static IconData modalityIcon(String id) => switch (id) {
    'strength' => Icons.fitness_center,
    'hiit' => Icons.bolt,
    'yoga' => Icons.self_improvement,
    'calisthenics' => Icons.sports_gymnastics,
    'cardio' => Icons.directions_run,
    'mobility' => Icons.accessibility_new,
    _ => Icons.sports,
  };

  /// Etiqueta de cualquier ID conocido; devuelve el ID si no hay etiqueta.
  static String label(Map<String, String> table, String id) => table[id] ?? id;
}
