# Catálogo de ejercicios de FitLife: fuentes y política de contenido

## Propósito

Este documento describe cómo se redactó el catálogo offline de ejercicios (`assets/exercises/catalog.json`) y las plantillas de rutina (`assets/exercises/templates.json`), y qué fuentes respaldan cada entrada. El contenido está pensado para uso educativo dentro de un proyecto universitario y no sustituye la orientación de un profesional del ejercicio o de la salud.

## Política de contenido

- **Redacción original.** Los nombres en español, las instrucciones y los errores frecuentes fueron escritos por el equipo con palabras propias. No se copiaron frases de las fuentes.
- **Fuentes consultadas el 2026-11-29.** Solo se citan páginas que se abrieron y leyeron durante la elaboración del catálogo. Cada ejercicio referencia al menos una fuente del registro superior (`sources`) del catálogo.
- **Qué respalda cada fuente.** Las páginas específicas de ejercicio respaldan la ejecución y la musculatura de ese ejercicio. Los listados por equipo respaldan nombre, parte del cuerpo objetivo, nivel y equipo. Las guías generales de actividad respaldan la clasificación de actividades aeróbicas.
- **Sin afirmaciones médicas.** No se incluyen promesas de resultados, calorías ni consejos de tratamiento de lesiones. Los valores sugeridos (series, repeticiones, tiempos, descansos) son ejemplos editables, conservadores y orientados a principiantes.
- **Estado `draft`.** Todas las entradas tienen `reviewStatus: draft`. Deben ser revisadas por el equipo y, idealmente, por un profesional cualificado antes de considerarse validadas.
- **Sin material propietario.** No se copiaron catálogos propietarios, imágenes ni videos. Las animaciones de la app son originales y se producen por separado.
- **Músculos.** Cuando la fuente no permite atribuir músculos con seguridad (algunas posturas de yoga, movilidad y cardio), los arreglos de músculos quedan vacíos y se usa `bodyRegions`.

## Fuentes

| id | Organización | Título | URL | Qué respalda | Ejercicios que la citan |
|---|---|---|---|---|---|
| `ace_equipment_no_equipment` | American Council on Exercise | Exercise Library: ejercicios sin equipo | https://www.acefitness.org/resources/everyone/exercise-library/equipment/no-equipment/ | Nombres, parte del cuerpo objetivo, nivel y equipo de ejercicios de peso corporal (listado paginado) | 34 |
| `ace_equipment_dumbbells` | American Council on Exercise | Exercise Library: ejercicios con mancuernas | https://www.acefitness.org/resources/everyone/exercise-library/equipment/dumbbells/ | Nombres, parte del cuerpo objetivo, nivel y equipo de ejercicios con mancuernas (listado paginado) | 21 |
| `ace_equipment_barbell` | American Council on Exercise | Exercise Library: ejercicios con barra | https://www.acefitness.org/resources/everyone/exercise-library/equipment/barbell/ | Nombres, parte del cuerpo objetivo, nivel y equipo de ejercicios con barra (listado paginado) | 17 |
| `ace_equipment_bands_cables` | American Council on Exercise | Exercise Library: bandas y cables | https://www.acefitness.org/resources/everyone/exercise-library/equipment/resistance-bands-cables/ | Nombres, parte del cuerpo objetivo y nivel de ejercicios con banda o cable | 1 |
| `ace_equipment_pull_up_bar` | American Council on Exercise | Exercise Library: barra de dominadas | https://www.acefitness.org/resources/everyone/exercise-library/equipment/pull-up-bar/ | Dominadas y dominadas supinas: parte del cuerpo objetivo (brazos y espalda) y nivel | 3 |
| `ace_seated_lat_pulldown` | American Council on Exercise | Exercise Library: Seated Lat Pulldown | https://www.acefitness.org/resources/everyone/exercise-library/158/seated-lat-pulldown/ | Ejecución y musculatura (espalda) del jalón al pecho en máquina | 1 |
| `ace_chest_press_barbell` | American Council on Exercise | Exercise Library: Chest Press (barra y banco) | https://www.acefitness.org/resources/everyone/exercise-library/5/chest-press/ | Ejecución y musculatura del press de banca con barra | 1 |
| `ace_seated_leg_press` | American Council on Exercise | Exercise Library: Seated Leg Press | https://www.acefitness.org/resources/everyone/exercise-library/154/seated-leg-press/ | Ejecución y musculatura (glúteos, cuádriceps, isquiotibiales) de la prensa de piernas | 1 |
| `ace_seated_row` | American Council on Exercise | Exercise Library: Seated Row | https://www.acefitness.org/resources/everyone/exercise-library/48/seated-row/ | Ejecución y musculatura (brazos y espalda) del remo sentado en polea | 1 |
| `ace_cat_cow` | American Council on Exercise | Exercise Library: Cat-Cow | https://www.acefitness.org/resources/everyone/exercise-library/15/cat-cow/ | Ejecución del gato-vaca (columna) | 1 |
| `ace_childs_pose` | American Council on Exercise | Exercise Library: Child's Pose | https://www.acefitness.org/resources/everyone/exercise-library/227/childs-pose/ | Ejecución y duración de la postura del niño | 1 |
| `ace_forward_lunge` | American Council on Exercise | Exercise Library: Forward Lunge | https://www.acefitness.org/resources/everyone/exercise-library/94/forward-lunge/ | Ejecución y musculatura de la zancada hacia adelante | 1 |
| `ace_bird_dog` | American Council on Exercise | Exercise Library: Bird-dog | https://www.acefitness.org/resources/everyone/exercise-library/14/bird-dog/ | Ejecución del perro de caza (abdomen, espalda, glúteos) | 1 |
| `ace_cobra` | American Council on Exercise | Exercise Library: Cobra | https://www.acefitness.org/resources/everyone/exercise-library/16/cobra/ | Ejecución, duración y precaución de la cobra | 1 |
| `ace_front_plank` | American Council on Exercise | Exercise Library: Front Plank | https://www.acefitness.org/resources/everyone/exercise-library/32/front-plank/ | Ejecución y musculatura (abdomen y espalda) de la plancha frontal | 1 |
| `ace_supine_dead_bug` | American Council on Exercise | Exercise Library: Supine Dead Bug | https://www.acefitness.org/resources/everyone/exercise-library/147/supine-dead-bug/ | Ejecución y musculatura (abdomen) del bicho muerto | 1 |
| `ace_warrior_i` | American Council on Exercise | Exercise Library: Warrior I | https://www.acefitness.org/resources/everyone/exercise-library/228/warrior-i/ | Ejecución, duración y musculatura del Guerrero I | 1 |
| `ace_bent_knee_push_up` | American Council on Exercise | Exercise Library: Bent Knee Push-up | https://www.acefitness.org/resources/everyone/exercise-library/13/bent-knee-push-up/ | Ejecución de pechadas con rodillas apoyadas | 1 |
| `ace_foundational_yoga_routine` | American Council on Exercise | 10-minute Foundational Yoga Routine | https://www.acefitness.org/resources/everyone/blog/6015/10-minute-foundational-yoga-routine/ | Ejecución y tiempos de sostén de posturas de yoga básicas | 14 |
| `ace_chair_yoga_poses` | American Council on Exercise | Chair Yoga Poses: 7 poses for better balance | https://www.acefitness.org/resources/everyone/blog/5478/chair-yoga-poses-7-poses-for-better-balance/ | Ejecución de posturas de yoga con apoyo (árbol, triángulo, palmera, luna creciente) | 4 |
| `ace_hiit_partner_workout` | American Council on Exercise | Double Up the Fun with HIIT | https://www.acefitness.org/resources/everyone/blog/7410/double-up-the-fun-with-hiit/ | Ejecución de ejercicios de intervalos (rodillas altas, burpees, estocadas con salto, escaladores, saltos de estrella) | 6 |
| `ace_top_25_at_home_exercises` | American Council on Exercise | Top 25 At-Home Exercises | https://www.acefitness.org/resources/everyone/blog/6593/top-25-at-home-exercises/ | Lista de ejercicios de peso corporal y notas breves de ejecución | 15 |
| `ace_beginner_at_home_workouts` | American Council on Exercise | A Guide to At-home Workouts for Beginners | https://www.acefitness.org/resources/everyone/blog/7855/a-guide-to-at-home-workouts-for-beginners/ | Ejecución breve de ejercicios caseros (burpee modificado, patinador, sentadilla sumo, plancha, giro ruso, bicicleta) | 22 |
| `ace_back_exercise_research` | American Council on Exercise | ACE-Sponsored Research: What Is the Best Back Exercise? | https://www.acefitness.org/continuing-education/certified/december-2018/7138/ace-sponsored-research-what-is-the-best-back-exercise/ | Musculatura trabajada por jalón, remos, dominadas y remo invertido | 7 |
| `nasm_seated_leg_curl` | National Academy of Sports Medicine | Exercise Library: Seated Leg Curl | https://www.nasm.org/resource-center/exercise-library/seated-leg-curl | Ejecución y musculatura (isquiotibiales) del curl de pierna sentado | 1 |
| `nasm_dumbbell_romanian_deadlift` | National Academy of Sports Medicine | Exercise Library: Dumbbell Romanian Deadlift | https://www.nasm.org/resource-center/exercise-library/dumbbell-romanian-deadlift | Ejecución y musculatura del peso muerto rumano con mancuernas | 1 |
| `nasm_chest_press_machine` | National Academy of Sports Medicine | Exercise Library: Chest Press Machine | https://www.nasm.org/resource-center/exercise-library/chest-press-machine | Ejecución y musculatura (pectoral, tríceps) del press de pecho en máquina | 1 |
| `nasm_bench_dips` | National Academy of Sports Medicine | Exercise Library: Bench Dips | https://www.nasm.org/resource-center/exercise-library/bench-dips | Ejecución de fondos en banco (la lista de músculos de esa página es inconsistente; no se usó para músculos) | 1 |
| `nhs_strength_exercises` | NHS (Reino Unido) | Strength exercises | https://www.nhs.uk/live-well/exercise/strength-and-flexibility-exercises/strength-exercises/ | Ejecución de ejercicios de fuerza básicos (sentarse y levantarse, elevación de talones, pechadas en pared, curl) | 4 |
| `nhs_flexibility_exercises` | NHS (Reino Unido) | Flexibility exercises | https://www.nhs.uk/live-well/exercise/strength-and-flexibility-exercises/flexibility-exercises/ | Ejecución de rotación de cuello, estiramiento de cuello, inclinación lateral y estiramiento de pantorrilla | 3 |
| `nhs_balance_exercises` | NHS (Reino Unido) | Balance exercises | https://www.nhs.uk/live-well/exercise/strength-and-flexibility-exercises/balance-exercises/ | Ejecución de subida a escalón y ejercicios de equilibrio | 1 |
| `nhs_sitting_exercises` | NHS (Reino Unido) | Sitting exercises | https://www.nhs.uk/live-well/exercise/strength-and-flexibility-exercises/sitting-exercises/ | Ejecución de ejercicios sentados de movilidad (pecho, torso, cadera, tobillo, cuello) | 5 |
| `nhs_walking_for_health` | NHS (Reino Unido) | Walking for health | https://www.nhs.uk/live-well/exercise/running-and-aerobic-exercises/walking-for-health/ | Pautas generales de caminata | 1 |
| `nhs_activity_guidelines_adults` | NHS (Reino Unido) | Physical activity guidelines for adults aged 19 to 64 | https://www.nhs.uk/live-well/exercise/exercise-guidelines/physical-activity-guidelines-for-adults-aged-19-to-64/ | Clasificación de actividades aeróbicas (caminata, ciclismo, natación, carrera, saltar la cuerda, subir escaleras) y de intervalos | 10 |
| `cdc_what_counts_aerobic` | Centers for Disease Control and Prevention | What Counts as Physical Activity for Adults | https://www.cdc.gov/physical-activity-basics/adding-adults/what-counts.html | Ejemplos de actividades aeróbicas moderadas y vigorosas (caminata, ciclismo, carrera, natación) | 4 |

La revisión del frente D añadió referencias específicas para el agarre y el recorrido de las dominadas supinas, la alternancia de la bicicleta abdominal y la variante de Triángulo de pie. El catálogo conserva las fuentes anteriores. [Dominadas supinas (ACE)](https://www.acefitness.org/continuing-education/certified/february-2025/8800/the-ace-do-it-better-series-chin-ups/) · [Bicicleta abdominal (ACE)](https://www.acefitness.org/getfit/studies/bestworstabexercises.pdf) · [Triángulo de pie (ACE)](https://www.acefitness.org/certifiednewsarticle/2530/make-your-women-say-om/)

## Conteos

- Ejercicios únicos: **136** (sin IDs duplicados).
- Por modalidad (un ejercicio puede pertenecer a varias, por lo que la suma supera el total):
  - Fuerza (`strength`): 68
  - Calistenia (`calisthenics`): 24
  - HIIT (`hiit`): 17
  - Yoga (`yoga`): 17
  - Movilidad (`mobility`): 16
  - Cardio (`cardio`): 10
- Ejercicios en más de una modalidad: 16.
- Plantillas de rutina: **16**.
- Fuentes en el registro: 38.

## Limitaciones conocidas

- Varias entradas se respaldan solo con un listado de la biblioteca de ACE o con una guía general, que confirman el nombre, el equipo, la parte del cuerpo objetivo y el nivel, pero no detallan cada paso. Los pasos de esas entradas siguen técnica estándar y deben revisarse. Entradas con solo ese tipo de fuente: 85.
- Las máquinas de cardio (elíptica, remo, escaladora, bicicleta estática) y el ciclismo al aire libre se apoyan solo en guías generales de actividad aeróbica; ninguna fuente consultada describe la técnica de cada máquina.
- Las dominadas asistidas con banda se apoyan en la página de dominadas de ACE, que no describe la variante asistida. Los fondos en banco usan una página de NASM cuya lista de músculos resultó inconsistente, por lo que los músculos se asignaron según la ejecución y no según esa lista.
- La carrera, la natación, el senderismo y la caminata no están cubiertos por una técnica específica; solo se respaldan como actividades aeróbicas.
- Los músculos secundarios son una simplificación para ordenar y filtrar el catálogo; pueden variar según la fuente.
- Las rutinas de ejemplo no están personalizadas y no consideran condiciones de salud individuales.
- Se recomienda que una persona con conocimientos de entrenamiento revise las intensidades sugeridas y los tags de impacto antes de publicar.

### Entradas con solo fuente de listado o guía general

`strength_push_up`, `strength_dumbbell_bench_press`, `strength_incline_dumbbell_press`, `strength_dumbbell_chest_fly`, `strength_dumbbell_pullover`, `strength_close_grip_bench_press`, `strength_dumbbell_row`, `strength_barbell_bent_over_row`, `strength_pull_up`, `strength_incline_reverse_fly`, `strength_band_high_row`, `strength_dumbbell_shrug`, `strength_superman`, `strength_barbell_deadlift`, `strength_dumbbell_shoulder_press`, `strength_barbell_shoulder_press`, `strength_dumbbell_lateral_raise`, `strength_dumbbell_front_raise`, `strength_barbell_curl`, `strength_dumbbell_hammer_curl`, `strength_lying_barbell_triceps_extension`, `strength_dumbbell_triceps_extension`, `strength_dumbbell_triceps_kickback`, `strength_wrist_curl`, `strength_squat`, `strength_goblet_squat`, `strength_barbell_back_squat`, `strength_dumbbell_front_squat`, `strength_bulgarian_split_squat`, `strength_barbell_reverse_lunge`, `strength_lateral_lunge`, `strength_barbell_romanian_deadlift`, `strength_single_leg_romanian_deadlift`, `strength_glute_bridge`, `strength_elevated_glute_bridge`, `strength_side_lying_hip_abduction`, `strength_side_lying_hip_adduction`, `strength_farmers_carry`, `strength_side_plank`, `strength_side_plank_knees`, `strength_crunch`, `strength_reverse_crunch`, `strength_russian_twist`, `strength_barbell_rollout`, `calisthenics_incline_push_up`, `calisthenics_staggered_push_up`, `calisthenics_push_up_single_leg_raise`, `calisthenics_inchworm`, `calisthenics_bear_crawl`, `calisthenics_single_leg_squat`, `calisthenics_split_squat`, `calisthenics_sumo_squat`, `calisthenics_lateral_plank_walk`, `calisthenics_plank_tap`, `calisthenics_downward_dog_to_push_up`, `calisthenics_assisted_pull_up`, `calisthenics_inverted_row`, `calisthenics_squat_to_calf_raise`, `hiit_step_jack`, `hiit_mountain_climber`, `hiit_step_back_burpee`, `hiit_squat_jump`, `hiit_march_in_place`, `hiit_skater_jump`, `hiit_skater_step`, `hiit_forward_linear_jump`, `hiit_jump_and_reach`, `mobility_standing_chest_stretch`, `mobility_overhead_triceps_stretch`, `mobility_shoulder_series_iytw`, `mobility_kneeling_hip_flexor_stretch`, `mobility_supine_90_90_hip_stretch`, `mobility_leg_crossover_stretch`, `mobility_butterfly_stretch`, `mobility_side_lying_quad_stretch`, `mobility_lat_stretch_90`, `cardio_running`, `cardio_cycling_outdoor`, `cardio_stationary_bike`, `cardio_elliptical`, `cardio_rowing_machine`, `cardio_stair_climber`, `cardio_jump_rope`, `cardio_swimming`, `cardio_hiking`.
