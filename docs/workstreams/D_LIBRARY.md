# Frente D · Biblioteca de ejercicios y HyperFrames

Rama `fix/training-media-quality`. El trabajo del frente D partió de `ef8c9220a93e34213875da38c94c14b26d35035c`. La rama incorporó `origin/main` en `fcf9c236a3ddb4e01d2f30899c483c4ef7f253b6` mediante `88d8bf0`. La revisión final es el commit de la rama que contiene este informe.

La hoja de ruta utilizada fue el adjunto `FITLIFE_ROADMAP (1).md`. La incorporación de la hoja de ruta al repositorio y su enlace desde `AGENTS.md` corresponden al frente E. Los cambios propios de esta rama se limitan a los archivos del frente D.

## Lote D-QA · 30 de noviembre de 2026

El lote partió de `6149bec0fb527db01bb85ce13d24a355fe62a9d1`. Tras consultar `origin`, la rama incluía `main` remoto (`fcf9c236a3ddb4e01d2f30899c483c4ef7f253b6`) y estaba cuatro commits por delante. Las correcciones, pruebas y resultados quedaron en commits locales por alcance.

### D1 · Inventario y cobertura

- Correspondencia exacta entre 136 IDs únicos, 136 entradas de manifiesto, 136 MP4 y 136 JPG declarados como recursos locales. Los MP4 suman 14 102 052 bytes y los JPG 814 803 bytes. Las 16 plantillas apuntan a fichas existentes. Hay 76 ejercicios por repeticiones, 56 por duración y 4 por distancia. Las referencias de las fichas apuntan a las 38 entradas del registro de fuentes. El validador comprobó los rangos de prescripción según el tipo de seguimiento.
- En 15 ejercicios se compararon 12 fotogramas por versión examinada, del estado inicial al retorno. Se cotejaron con las instrucciones, los errores frecuentes, los músculos nombrados, la faceta de equipo, los apoyos, el recorrido y la fuente correspondiente. Se reprodujeron los 15 clips actuales de principio a fin a velocidad normal en Chrome desde archivos locales. Los 121 restantes conservan las observaciones del lote anterior y siguen pendientes de revisión focalizada. Las 136 fichas mantienen `draft` y los 136 medios `pending_review`. [Matriz por ID](D_LIBRARY_REVIEW.csv)
- Se volvieron a consultar las referencias específicas del jalón, press de banca y peso muerto rumano con mancuernas. En el jalón, la referencia describe el apoyo por encima del muslo y el descenso al pecho. El burpee adaptado de ACE respalda el paso de salida y la elevación de talones, mientras que el regreso pie a pie se tomó de la variante de la ficha. Las referencias generales del remo y la bicicleta respaldan la clasificación. El agarre del press y el ajuste del asiento de bicicleta quedan señalados para otro lote. [Jalón en ACE](https://www.acefitness.org/resources/everyone/exercise-library/158/seated-lat-pulldown/) · [Press de banca en ACE](https://www.acefitness.org/resources/everyone/exercise-library/5/chest-press/) · [Peso muerto rumano en NASM](https://www.nasm.org/resource-center/exercise-library/dumbbell-romanian-deadlift) · [Burpee adaptado en ACE](https://www.acefitness.org/resources/everyone/blog/7855/a-guide-to-at-home-workouts-for-beginners/)

### D2 · Correcciones verificadas

| ID | Reproducción en la base | Corrección comprobada en los fotogramas |
|---|---|---|
| `strength_lat_pulldown` | La almohadilla quedaba adelantada respecto al muslo. La barra se detenía alta. | La almohadilla cubre el muslo y la barra llega más cerca de la parte alta del pecho. |
| `hiit_burpee` | Ambos apoyos de rodilla seguían presentes durante la fase que la ficha describe como plancha. | Manos y puntas de los pies sostienen la plancha alta. La salida termina en salto. |
| `hiit_step_back_burpee` | La fase baja apoyaba las rodillas y la variante mostraba poco contraste entre los pasos. | Hay un apoyo sostenido de manos, un paso por pie, plancha alta y elevación de talones. |

La revisión del primer render de los burpees reveló que la rodilla podía cruzar visualmente la esterilla durante la transición y que la puntera se hundía al girar el pie. Se ajustaron la altura de la cadera y la trayectoria de cada pie, y se volvieron a exportar solo los dos burpees. La revisión numérica de 100 muestras por variante confirmó que cada muñeca se mantiene en `y=422` durante el tramo de apoyo con el rig a escala de diseño. Se regeneraron tres MP4 y sus pósteres en total. [Antes y después, 12 fotogramas por versión](../screenshots/training_library/13_frente_dqa_demostraciones.jpg)

### D3 · Biblioteca, reproductor y accesibilidad

En Fuerza, al seleccionar **Pecho** y buscar «ejercicio inexistente» se reproducían dos acciones **Limpiar filtros** en el mismo estado vacío. La prueba falló con dos coincidencias. El estado vacío ofrece ahora una sola acción, que borra la consulta y los filtros activos y vuelve a mostrar el total de Fuerza.

Se probaron la búsqueda con alias y tildes, las facetas combinadas, la vuelta de la ficha con filtros conservados, las plantillas y la persistencia de favoritos de **Mis rutinas**. Se ejecutaron doce combinaciones de diseño en biblioteca, ficha y selección múltiple, con 320 y 360 dp, textos al 100, 130 y 200 % y ambos temas. Una prueba comprueba que el botón de vídeo mide al menos 48 × 48 dp y tiene un área semántica separada de la ilustración. El adaptador de prueba cubre inicio explícito con reducción de movimiento, pausa y retorno, error y póster, salida durante la carga y 20 aperturas reales de ruta alternando dos fichas. Se liberaron los 20 controladores de prueba. El reproductor existente pasó esos escenarios.

### Verificación de esta entrega

| Comando | Resultado |
|---|---|
| `npm ci --no-audit --no-fund` desde `media/hyperframes` | 78 paquetes instalados desde el lock existente. Node 24.13.0 y HyperFrames 0.9.107. |
| `node media/hyperframes/scripts/build.mjs --validate` | 136/136 composiciones dentro de las tolerancias del rig y sin discontinuidad en el bucle. |
| `node media/hyperframes/scripts/build.mjs --check --render --only strength_lat_pulldown,hiit_burpee,hiit_step_back_burpee --jobs 2 --workers 1` | Comprobación y render de 3 IDs. Tras ajustar el contacto se repitió con `--only hiit_burpee,hiit_step_back_burpee`. |
| `node media/hyperframes/scripts/build.mjs --verify` | 136 MP4 distintos decodificados de inicio a fin. Perfil H.264 Constrained Baseline 3.1, 512 × 512, 30 fps, `yuv420p`, sin cuadros B ni audio. |
| `dart format` sobre los tres Dart editados y `flutter analyze --no-pub` | Formato comprobado. Análisis sin incidencias. Flutter 3.50.1 y Dart 3.14.0. |
| `flutter test --no-pub test/training_library_test.dart test/exercise_demo_test.dart` | 42 pruebas aprobadas. |
| `flutter test --no-pub --concurrency=2 --reporter expanded` | 132 pruebas aprobadas. |
| `flutter build apk --debug --no-pub` | APK de depuración para `armeabi-v7a`, `arm64-v8a` y `x86_64`. Se cotejaron por SHA-256 los 275 recursos de biblioteca empaquetados (3 JSON, 136 MP4 y 136 JPG) con los del repositorio. SHA-256 del APK `001cb8cc89f158e4a321d2c4a2531851fdaeb458c2fdddbae76b2476e50e19d4`. |

ADB no detectó dispositivos. Quedan pendientes el recorrido en Android físico, modo avión, TalkBack y la revisión humana de técnica. Chrome y los widgets sirvieron para comprobar software y archivos locales. Se validaron las poses ilustradas dentro del rig 2D y la entrega conserva su estado abierto.

**Contrato con A y coordinación con E.** Los IDs canónicos y el formato de prescripción conservan el contrato documentado. La ficha permite la demostración bajo demanda y puede mostrar instrucciones y músculos si falla la reproducción. El catálogo permanece separado de los datos de la rutina. Los resultados y pendientes de revisión se concentran en este informe y en la matriz. [Contrato de la biblioteca](../TRAINING_LIBRARY.md) · [Contrato compartido](../CONTRACT.md)

## Reproducción y biblioteca · lote anterior

- La interacción original iniciaba el video cuando terminaba la carga después de pasar la aplicación a segundo plano. Una prueba con un evento de inicialización retrasado reprodujo la llamada a `play` en ese estado. El reproductor ahora cancela ese inicio al perder visibilidad, pausa durante cambios de ruta o de ciclo de vida y espera una acción para reanudar.
- El controlador se libera incluso al salir durante la carga. El temporizador de ocho segundos se cancela al terminar o abandonar la carga. Un error de decodificación durante la reproducción recupera el póster y anuncia el estado. El control de reproducción expone una acción semántica y su etiqueta de estado.
- Ciclismo exterior se filtra por **Bicicleta**; la bicicleta estática conserva **Máquina de cardio**. Pechadas inclinadas se clasifica con banco, el ejemplo de superficie elevada que muestra la ficha. Las dos salen de **Sin equipo**. La búsqueda por alias y las 16 plantillas conservan el formato de datos existente.
- Las fuentes específicas nuevas respaldan el agarre en dominadas supinas, la alternancia de bicicleta abdominal y la variante de Triángulo de pie. Se aclaró el apoyo trasero de Guerrero I y se revisó el giro de cuello frente al ejemplo del NHS. [Fuentes y límites del catálogo](../EXERCISE_CATALOG_SOURCES.md) · [Guerrero I](https://www.acefitness.org/resources/everyone/exercise-library/228/warrior-i/) · [Movilidad sentada](https://www.nhs.uk/live-well/exercise/sitting-exercises/)

## Pruebas automatizadas antes de sincronizar con main

| Comprobación | Herramienta y resultado |
|---|---|
| Dependencias | `flutter pub get --enforce-lockfile` completado. El lock conserva las versiones. |
| Análisis | `flutter analyze --no-pub` completado, sin incidencias. Flutter 3.50.1 y Dart 3.14.0 en Windows. |
| Regresiones | `flutter test --no-pub --concurrency=2 --reporter expanded` completado con 110 pruebas. Incluye seis casos nuevos del reproductor y uno de equipo, más pruebas existentes de alias, filtros combinados, varias selecciones, plantillas, cancelación, respaldo visual y datos anteriores. |
| Geometría y decodificación | `node media/hyperframes/scripts/build.mjs --verify` completado. Valida el rig, el encuadre, los apoyos y el bucle de 136 composiciones. FFprobe y FFmpeg comprobaron los 136 MP4 distintos en H.264 Constrained Baseline nivel 3.1, 512 × 512, 30 fps, `yuv420p`, sin cuadros B ni audio. |
| Render | `node media/hyperframes/scripts/build.mjs --check --render --only <ids>` completado para los siete IDs marcados en la matriz. Chrome excedió el tiempo de espera al comprobar Guerrero I en el primer lote. Triángulo y Guerrero I pasaron en una segunda ejecución con un trabajador por vez. HyperFrames 0.9.107, Node 24.13.0 y FFmpeg 9.0.2. |
| Paquete Android | `flutter build apk --debug --no-pub --target-platform android-x64` completado. Se compararon los bytes de los 136 MP4, 136 JPG y el manifiesto empaquetados con los archivos de la rama. SHA-256 del APK `761cec4fdc3f634f9265376e6f170de58195442f8b5f75a4f9365696907c67f3`. |

## Validación tras sincronizar con main

El árbol de la integración `88d8bf0` pasó `flutter pub get --enforce-lockfile`, `flutter analyze --no-pub` sin incidencias y las **119 pruebas** de `flutter test --no-pub --concurrency=2 --reporter expanded`. `node media/hyperframes/scripts/build.mjs --verify` volvió a decodificar los 136 MP4. Los resultados de dispositivo y del APK corresponden a la revisión del frente D anterior a esta sincronización.

## Pruebas Android

El APK del frente D previo a la sincronización con `main` se instaló en el Pixel 10 Pro virtual con Android API 36. La búsqueda por «flexiones» mostró Pechadas y se abrió su ficha con la acción semántica de reproducción disponible. Los bloqueos del lanzador y de System UI dificultaron la ejecución.

Quedaron pendientes de confirmar en el emulador la reproducción completa, la pausa y reanudación, el cambio de ruta y de ciclo de vida, las 20 aperturas consecutivas, el modo avión y el tema oscuro. Las pruebas de widget cubren la pausa, la reanudación explícita, la carga en segundo plano, la salida durante la carga y el respaldo con póster.

## Método y límites de la revisión

Se extrajeron cinco fotogramas de cada uno de los 136 clips, distribuidos entre el inicio, las fases intermedias y el retorno. Se cotejaron las instrucciones, el equipo, las zonas musculares de la ficha, el tipo de apoyo y la distinción entre variantes. Los 38 enlaces del registro respondieron HTTP 2xx. Las URLs de ACE y NHS citadas en los cambios se contrastaron además con sus instrucciones publicadas. La columna de fuentes registra las referencias de cada ficha y el [inventario de fuentes](../EXERCISE_CATALOG_SOURCES.md) indica qué pueden respaldar. Los fotogramas de los siete clips ajustados se pueden comparar en la [lámina de antes y después](../screenshots/training_library/12_frente_d_demostraciones.jpg).

Las muestras y las comprobaciones de geometría y códec sirven para detectar problemas técnicos y discrepancias visibles. Sigue pendiente la revisión humana de técnica. Las 136 fichas conservan `draft` y los 136 medios `pending_review`. Las fuentes generales de cardio respaldan clasificación y actividad, con cobertura limitada del gesto y la secuencia de máquinas específicas. Las observaciones de la matriz señalan dónde conviene revisar el clip completo y el apoyo o el ángulo de cámara con una persona competente.

El alcance de dispositivo se limita al Pixel 10 Pro virtual. Quedan pendientes la comprobación en teléfono físico y el recorrido completo con TalkBack. Los casos de error y arranque con inicialización retrasada se ejercitaron con un adaptador de prueba del reproductor.

## Matriz histórica por ID · revisión 6149bec

Cada hash identifica los bytes del MP4 antes de D-QA. Para los hashes de los archivos actuales, consulta la [matriz D-QA](D_LIBRARY_REVIEW.csv). Para obtener el SHA-256 completo, ejecutar `Get-FileHash -Algorithm SHA256 -LiteralPath assets/exercises/videos/<id>.mp4`. Los 136 clips usan la versión de codificación `avc-baseline-512-v1`.

Los MP4 suman **14,090,129 bytes** y los pósteres **814,652 bytes**.

| ID | SHA-256 MP4 (12 hex) | Hallazgo de la revisión editorial | Fuentes de la ficha | Resultado | Responsable |
|---|---|---|---|---|---|
| `calisthenics_assisted_pull_up` | `1ba12f359605` | Codos separados y lazo de la banda visible. | `ace_equipment_pull_up_bar`, `ace_back_exercise_research` | MP4 y JPG ajustados | D |
| `calisthenics_bear_crawl` | `c3e712a53151` | La vista lateral superpone manos y pies. Revisar apoyos contralaterales. | `ace_equipment_no_equipment` | Observación visual | D |
| `calisthenics_downward_dog_to_push_up` | `220e78789559` | Cadera elevada, plancha y descenso reconocibles. | `ace_beginner_at_home_workouts` | Observación visual | D |
| `calisthenics_inchworm` | `8f8183a8eb15` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment` | Conservado | D |
| `calisthenics_incline_push_up` | `e5747ce6dafa` | Banco estable visible. Se actualizó el filtro de equipo. | `ace_beginner_at_home_workouts`, `ace_top_25_at_home_exercises` | Equipo corregido | D |
| `calisthenics_inverted_row` | `074788de666f` | Sin discrepancia evidente en la muestra. | `ace_back_exercise_research` | Conservado | D |
| `calisthenics_knee_push_up` | `e401ec7ca936` | Rodillas apoyadas y recorrido del pecho visibles. | `ace_bent_knee_push_up`, `ace_equipment_no_equipment` | Observación visual | D |
| `calisthenics_lateral_plank_walk` | `164f00df816a` | La vista lateral limita la lectura de desplazamiento lateral. | `ace_beginner_at_home_workouts` | Observación visual | D |
| `calisthenics_plank_tap` | `003ac528a0b2` | Despegue alterno de manos. El hombro opuesto queda solapado. | `ace_beginner_at_home_workouts` | Observación visual | D |
| `calisthenics_push_up_single_leg_raise` | `c7bd0a741913` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment`, `ace_top_25_at_home_exercises` | Conservado | D |
| `calisthenics_single_leg_squat` | `29c1e1c87789` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment` | Conservado | D |
| `calisthenics_split_squat` | `fe3f72747d63` | Sin discrepancia evidente en la muestra. | `ace_beginner_at_home_workouts` | Conservado | D |
| `calisthenics_squat_to_calf_raise` | `4aa26cd08e51` | Sin discrepancia evidente en la muestra. | `ace_beginner_at_home_workouts` | Conservado | D |
| `calisthenics_staggered_push_up` | `049a1b46e980` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment` | Conservado | D |
| `calisthenics_sumo_squat` | `90bca332ed30` | Sin discrepancia evidente en la muestra. | `ace_beginner_at_home_workouts` | Conservado | D |
| `calisthenics_wall_push_up` | `d569439deb61` | Sin discrepancia evidente en la muestra. | `nhs_strength_exercises` | Conservado | D |
| `cardio_cycling_outdoor` | `bf322f6f59d8` | Bicicleta visible. Se actualizó el filtro de equipo. | `cdc_what_counts_aerobic`, `nhs_activity_guidelines_adults` | Equipo corregido | D |
| `cardio_elliptical` | `286b65a0ce66` | Manijas y pedales visibles. Fuente de clasificación general. | `nhs_activity_guidelines_adults` | Observación visual | D |
| `cardio_hiking` | `09b0a099e152` | La pendiente diferencia el senderismo de la caminata. | `nhs_activity_guidelines_adults` | Observación visual | D |
| `cardio_jump_rope` | `1bd97190132c` | Sin discrepancia evidente en la muestra. | `nhs_activity_guidelines_adults` | Conservado | D |
| `cardio_rowing_machine` | `d866fd6232d1` | Asiento y mango visibles. Revisión fina de la secuencia pendiente. | `nhs_activity_guidelines_adults` | Observación visual | D |
| `cardio_running` | `a3e9a06168d5` | Sin discrepancia evidente en la muestra. | `nhs_activity_guidelines_adults`, `cdc_what_counts_aerobic` | Conservado | D |
| `cardio_stair_climber` | `51506bf7ab02` | Sin discrepancia evidente en la muestra. | `nhs_activity_guidelines_adults` | Conservado | D |
| `cardio_stationary_bike` | `bb9620feb6bc` | Sin discrepancia evidente en la muestra. | `cdc_what_counts_aerobic`, `nhs_activity_guidelines_adults` | Conservado | D |
| `cardio_swimming` | `e987f0500b8a` | La superficie de agua y la brazada de la variante ilustrada son visibles. | `cdc_what_counts_aerobic`, `nhs_activity_guidelines_adults` | Observación visual | D |
| `cardio_walking` | `630e654048a4` | Sin discrepancia evidente en la muestra. | `nhs_walking_for_health`, `nhs_activity_guidelines_adults` | Conservado | D |
| `hiit_burpee` | `7099642435df` | Transición de pie a plancha y retorno. Revisar altura de cadera durante el apoyo. | `ace_beginner_at_home_workouts`, `ace_hiit_partner_workout` | Observación visual | D |
| `hiit_forward_linear_jump` | `58e788deb2e1` | Se distinguen ida, retorno y aterrizajes. | `ace_equipment_no_equipment` | Observación visual | D |
| `hiit_high_knees` | `af65c23d66d0` | Sin discrepancia evidente en la muestra. | `ace_hiit_partner_workout` | Conservado | D |
| `hiit_jump_and_reach` | `439980339562` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment` | Conservado | D |
| `hiit_jump_lunge` | `b9c5d3702b9d` | Sin discrepancia evidente en la muestra. | `ace_hiit_partner_workout`, `ace_beginner_at_home_workouts` | Conservado | D |
| `hiit_jumping_jack` | `3c2952a3c4c7` | Sin discrepancia evidente en la muestra. | `ace_beginner_at_home_workouts`, `ace_hiit_partner_workout` | Conservado | D |
| `hiit_march_in_place` | `ca61a7cac548` | Sin discrepancia evidente en la muestra. | `ace_beginner_at_home_workouts` | Conservado | D |
| `hiit_mountain_climber` | `a38dc127c024` | Alternancia de rodillas con manos apoyadas. | `ace_equipment_no_equipment`, `ace_beginner_at_home_workouts` | Observación visual | D |
| `hiit_side_shuffle` | `e34a31cc0ca0` | Sin discrepancia evidente en la muestra. | `ace_hiit_partner_workout` | Conservado | D |
| `hiit_skater_jump` | `c16c6ff79922` | Sin discrepancia evidente en la muestra. | `ace_beginner_at_home_workouts` | Conservado | D |
| `hiit_skater_step` | `681771501bda` | Sin discrepancia evidente en la muestra. | `ace_beginner_at_home_workouts` | Conservado | D |
| `hiit_squat_jump` | `950addee420e` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment`, `ace_beginner_at_home_workouts` | Conservado | D |
| `hiit_star_jack` | `df30430f442e` | Sin discrepancia evidente en la muestra. | `ace_hiit_partner_workout` | Conservado | D |
| `hiit_step_back_burpee` | `917442bcd75e` | La vista dificulta distinguir un paso atrás por pie. | `ace_beginner_at_home_workouts` | Observación visual | D |
| `hiit_step_jack` | `25ae8458e140` | Sin discrepancia evidente en la muestra. | `ace_beginner_at_home_workouts` | Conservado | D |
| `mobility_butterfly_stretch` | `9278ebf9f5b7` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment` | Conservado | D |
| `mobility_kneeling_hip_flexor_stretch` | `bf5b0b6faea3` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment` | Conservado | D |
| `mobility_lat_stretch_90` | `e30a565beef7` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment` | Conservado | D |
| `mobility_leg_crossover_stretch` | `004c2a70968f` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment` | Conservado | D |
| `mobility_neck_rotation` | `367bc0b8f970` | Giro a altura constante y referencia de orientación. | `nhs_flexibility_exercises`, `nhs_sitting_exercises` | MP4 y JPG ajustados | D |
| `mobility_neck_side_stretch` | `ec4d441d0b70` | Inclinación lateral diferenciada de rotación. Presenta un lado. | `nhs_flexibility_exercises`, `ace_equipment_no_equipment` | Observación visual | D |
| `mobility_overhead_triceps_stretch` | `2d6809d595bb` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment` | Conservado | D |
| `mobility_seated_ankle_pumps` | `b0ad4595b38d` | Sin discrepancia evidente en la muestra. | `nhs_sitting_exercises` | Conservado | D |
| `mobility_seated_chest_stretch` | `efa2f1a7d987` | Sin discrepancia evidente en la muestra. | `nhs_sitting_exercises` | Conservado | D |
| `mobility_seated_hip_march` | `a0b6c04687e2` | Sin discrepancia evidente en la muestra. | `nhs_sitting_exercises` | Conservado | D |
| `mobility_seated_thoracic_rotation` | `f249d2bb61aa` | El giro queda estilizado en la proyección frontal. | `nhs_sitting_exercises` | Observación visual | D |
| `mobility_shoulder_series_iytw` | `353a9771ed79` | Las formas se identifican desde arriba. Elevación sobre la esterilla poco visible. | `ace_equipment_no_equipment` | Observación visual | D |
| `mobility_side_lying_quad_stretch` | `9f8c3a5ed9f5` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment` | Conservado | D |
| `mobility_standing_chest_stretch` | `5b32917ead06` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment` | Conservado | D |
| `mobility_supine_90_90_hip_stretch` | `239b4af7c7cd` | La proyección lateral reduce la lectura del cruce. | `ace_equipment_no_equipment` | Observación visual | D |
| `mobility_wall_calf_stretch` | `94cd13b0b691` | Dos apoyos y pared visibles. Revisar extensión posterior. | `nhs_flexibility_exercises` | Observación visual | D |
| `strength_band_high_row` | `0db4064e1fea` | Sin discrepancia evidente en la muestra. | `ace_equipment_bands_cables` | Conservado | D |
| `strength_barbell_back_squat` | `bfd50faac641` | La barra sigue la espalda alta. El soporte inicial queda fuera del clip. | `ace_equipment_barbell` | Observación visual | D |
| `strength_barbell_bench_press` | `39b07475cc28` | Recorrido hacia el pecho y apoyo de pies visibles. | `ace_chest_press_barbell`, `ace_equipment_barbell` | Observación visual | D |
| `strength_barbell_bent_over_row` | `0a0f0069a738` | Sin discrepancia evidente en la muestra. | `ace_equipment_barbell`, `ace_back_exercise_research` | Conservado | D |
| `strength_barbell_curl` | `648077835d22` | Flexión de codo con barra y torso quieto. | `ace_equipment_barbell` | Observación visual | D |
| `strength_barbell_deadlift` | `ab140872977c` | La barra se acerca al suelo, a diferencia del rumano. | `ace_equipment_barbell` | Observación visual | D |
| `strength_barbell_reverse_lunge` | `8456759ed703` | Sin discrepancia evidente en la muestra. | `ace_equipment_barbell` | Conservado | D |
| `strength_barbell_rollout` | `c5886bc94522` | Sin discrepancia evidente en la muestra. | `ace_equipment_barbell` | Conservado | D |
| `strength_barbell_romanian_deadlift` | `e97c421ed6e3` | Bisagra y barra junto a la pierna. | `ace_equipment_barbell` | Observación visual | D |
| `strength_barbell_shoulder_press` | `1f4518a22e8c` | Sin discrepancia evidente en la muestra. | `ace_equipment_barbell` | Conservado | D |
| `strength_bench_dip` | `4ce9a30ec160` | Sin discrepancia evidente en la muestra. | `ace_beginner_at_home_workouts`, `nasm_bench_dips` | Conservado | D |
| `strength_bicycle_crunch` | `fda8ba015c63` | Hombros elevados y pedal alterno. La cámara lateral simplifica el giro. | `ace_beginner_at_home_workouts`, `ace_bicycle_maneuver` | MP4 y JPG ajustados | D |
| `strength_bird_dog` | `307f08dcf50e` | Sin discrepancia evidente en la muestra. | `ace_bird_dog`, `ace_equipment_no_equipment` | Conservado | D |
| `strength_bulgarian_split_squat` | `d968951b7516` | Sin discrepancia evidente en la muestra. | `ace_equipment_dumbbells` | Conservado | D |
| `strength_calf_raise` | `4fb08ef2d658` | Sin discrepancia evidente en la muestra. | `nhs_strength_exercises`, `ace_equipment_no_equipment` | Conservado | D |
| `strength_chin_up` | `a95f3c066956` | Codos separados, menor distancia entre las manos y fuente específica de agarre. | `ace_equipment_pull_up_bar`, `ace_back_exercise_research`, `ace_chin_up_technique` | MP4 y JPG ajustados | D |
| `strength_close_grip_bench_press` | `571298677476` | Sin discrepancia evidente en la muestra. | `ace_equipment_barbell`, `ace_equipment_no_equipment` | Conservado | D |
| `strength_crunch` | `39116e3fbcfd` | Se despegan los hombros y los pies siguen apoyados. | `ace_equipment_no_equipment`, `ace_top_25_at_home_exercises` | Observación visual | D |
| `strength_dead_bug` | `661cb458908a` | Sin discrepancia evidente en la muestra. | `ace_supine_dead_bug` | Conservado | D |
| `strength_dumbbell_bench_press` | `1edec42a5013` | Banco plano y empuje vertical sobre el pecho. | `ace_equipment_dumbbells`, `ace_equipment_barbell` | Observación visual | D |
| `strength_dumbbell_chest_fly` | `349c6d3deb27` | La planta muestra el arco. La altura queda en el texto. | `ace_equipment_dumbbells`, `ace_equipment_barbell` | Observación visual | D |
| `strength_dumbbell_curl` | `6f9a35211bcd` | Flexión de codo con mancuerna. Se distingue del agarre martillo. | `ace_equipment_dumbbells`, `nhs_strength_exercises` | Observación visual | D |
| `strength_dumbbell_front_raise` | `20a46b92ab97` | Sin discrepancia evidente en la muestra. | `ace_equipment_dumbbells` | Conservado | D |
| `strength_dumbbell_front_squat` | `1ad4ef7d61dc` | Sin discrepancia evidente en la muestra. | `ace_equipment_dumbbells` | Conservado | D |
| `strength_dumbbell_hammer_curl` | `e996adca2043` | Sin discrepancia evidente en la muestra. | `ace_equipment_dumbbells` | Conservado | D |
| `strength_dumbbell_lateral_raise` | `563059aae9d2` | Sin discrepancia evidente en la muestra. | `ace_equipment_dumbbells` | Conservado | D |
| `strength_dumbbell_pullover` | `25f3334a5e16` | Sin discrepancia evidente en la muestra. | `ace_equipment_dumbbells`, `ace_equipment_barbell` | Conservado | D |
| `strength_dumbbell_row` | `ca76c050168b` | Banco, apoyos y recorrido hacia la cadera. | `ace_equipment_dumbbells` | Observación visual | D |
| `strength_dumbbell_shoulder_press` | `e0ad6d61ae7d` | Sin discrepancia evidente en la muestra. | `ace_equipment_dumbbells` | Conservado | D |
| `strength_dumbbell_shrug` | `e7f48b50d7f1` | Sin discrepancia evidente en la muestra. | `ace_equipment_dumbbells` | Conservado | D |
| `strength_dumbbell_triceps_extension` | `d274bc3677d1` | Sin discrepancia evidente en la muestra. | `ace_equipment_dumbbells` | Conservado | D |
| `strength_dumbbell_triceps_kickback` | `324da0610833` | Sin discrepancia evidente en la muestra. | `ace_equipment_dumbbells` | Conservado | D |
| `strength_elevated_glute_bridge` | `068a7965ca61` | Sin discrepancia evidente en la muestra. | `ace_equipment_dumbbells`, `ace_equipment_barbell` | Conservado | D |
| `strength_farmers_carry` | `7319a7aa400a` | Sin discrepancia evidente en la muestra. | `ace_equipment_dumbbells` | Conservado | D |
| `strength_glute_bridge` | `22eda858a76e` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment`, `ace_top_25_at_home_exercises` | Conservado | D |
| `strength_goblet_squat` | `1b2bd5acab98` | Sin discrepancia evidente en la muestra. | `ace_equipment_dumbbells` | Conservado | D |
| `strength_incline_dumbbell_press` | `45ca5615db4c` | Sin discrepancia evidente en la muestra. | `ace_equipment_dumbbells` | Conservado | D |
| `strength_incline_reverse_fly` | `f760c36e24bc` | El plano frontal dificulta leer la inclinación y el apoyo del pecho. | `ace_equipment_dumbbells`, `ace_equipment_barbell` | Observación visual | D |
| `strength_lat_pulldown` | `6660cc934852` | Polea y descenso de la barra hacia el pecho. | `ace_seated_lat_pulldown`, `ace_back_exercise_research` | Observación visual | D |
| `strength_lateral_lunge` | `38437b061ff8` | El apoyo contrario aparece flexionado. Revisar extensión y alternancia. | `ace_equipment_no_equipment`, `ace_top_25_at_home_exercises` | Observación visual | D |
| `strength_leg_press` | `bf8f49a3ae06` | Respaldo, plataforma y retorno visibles. | `ace_seated_leg_press` | Observación visual | D |
| `strength_lunge` | `56b734ff678c` | Sin discrepancia evidente en la muestra. | `ace_forward_lunge`, `ace_top_25_at_home_exercises` | Conservado | D |
| `strength_lying_barbell_triceps_extension` | `b607304b2ff1` | Sin discrepancia evidente en la muestra. | `ace_equipment_barbell` | Conservado | D |
| `strength_machine_chest_press` | `6a2b4a09efcb` | Sin discrepancia evidente en la muestra. | `nasm_chest_press_machine` | Conservado | D |
| `strength_plank` | `cc52e3ed84f6` | Antebrazos apoyados y fase de sostén identificable. | `ace_front_plank`, `ace_top_25_at_home_exercises` | Observación visual | D |
| `strength_pull_up` | `d1d9078f2714` | Codos separados durante el ascenso y agarre ancho. | `ace_equipment_pull_up_bar`, `ace_back_exercise_research` | MP4 y JPG ajustados | D |
| `strength_push_up` | `9ee9219208e5` | Manos fijas y cuerpo alineado en la muestra. | `ace_equipment_no_equipment`, `ace_top_25_at_home_exercises` | Observación visual | D |
| `strength_reverse_crunch` | `6b2970bf1d27` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment`, `ace_top_25_at_home_exercises` | Conservado | D |
| `strength_romanian_deadlift` | `cde74788bfe5` | Bisagra con mancuernas cerca de las piernas. | `nasm_dumbbell_romanian_deadlift`, `ace_equipment_barbell` | Observación visual | D |
| `strength_russian_twist` | `affdd732818f` | Sin discrepancia evidente en la muestra. | `ace_beginner_at_home_workouts` | Conservado | D |
| `strength_seated_cable_row` | `eb50c448d972` | Polea, apoyo y trayectoria hacia el abdomen. | `ace_seated_row`, `ace_back_exercise_research` | Observación visual | D |
| `strength_seated_leg_curl` | `d92f882115e6` | Sin discrepancia evidente en la muestra. | `nasm_seated_leg_curl` | Conservado | D |
| `strength_side_lying_hip_abduction` | `1d31be4ed87b` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment`, `ace_top_25_at_home_exercises` | Conservado | D |
| `strength_side_lying_hip_adduction` | `d298610c1ffd` | La superposición dificulta distinguir la pierna inferior activa. | `ace_equipment_no_equipment`, `ace_top_25_at_home_exercises` | Observación visual | D |
| `strength_side_plank` | `2b3e087262ca` | Sin discrepancia evidente en la muestra. | `ace_top_25_at_home_exercises`, `ace_beginner_at_home_workouts` | Conservado | D |
| `strength_side_plank_knees` | `920a0a68caa9` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment`, `ace_top_25_at_home_exercises` | Conservado | D |
| `strength_single_leg_romanian_deadlift` | `9fd97f9a0da0` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment` | Conservado | D |
| `strength_sit_to_stand` | `8a6029853f40` | Sin discrepancia evidente en la muestra. | `nhs_strength_exercises` | Conservado | D |
| `strength_squat` | `b7c00939b2db` | Descenso de cadera con pies apoyados y regreso a la vertical. | `ace_equipment_no_equipment`, `ace_beginner_at_home_workouts` | Observación visual | D |
| `strength_step_up` | `209b04840b8f` | Cajón y mancuernas visibles. Se ilustra una pierna adelantada. | `ace_equipment_dumbbells`, `nhs_balance_exercises` | Observación visual | D |
| `strength_superman` | `10a4f842917b` | Sin discrepancia evidente en la muestra. | `ace_equipment_no_equipment`, `ace_top_25_at_home_exercises` | Conservado | D |
| `strength_wrist_curl` | `93f8ee3553bb` | Sin discrepancia evidente en la muestra. | `ace_equipment_dumbbells` | Conservado | D |
| `yoga_bridge` | `20765d88b3fe` | Sin discrepancia evidente en la muestra. | `ace_foundational_yoga_routine` | Conservado | D |
| `yoga_cat_cow` | `afe192b3a217` | Cambian la curvatura y la cabeza. Línea punteada de movilidad. | `ace_cat_cow`, `ace_foundational_yoga_routine` | Observación visual | D |
| `yoga_child_pose` | `49be4d8f1bac` | Sin discrepancia evidente en la muestra. | `ace_childs_pose`, `ace_foundational_yoga_routine` | Conservado | D |
| `yoga_cobra` | `91e55daf5efc` | Sin discrepancia evidente en la muestra. | `ace_cobra`, `ace_foundational_yoga_routine` | Conservado | D |
| `yoga_crescent_moon_side_stretch` | `39bc2089fe14` | Sin discrepancia evidente en la muestra. | `ace_chair_yoga_poses` | Conservado | D |
| `yoga_downward_dog` | `395871214ac9` | Sin discrepancia evidente en la muestra. | `ace_foundational_yoga_routine`, `ace_top_25_at_home_exercises` | Conservado | D |
| `yoga_low_lunge` | `2389d0ce6ff6` | Rodilla posterior apoyada, rasgo diferenciador frente a Guerrero I. | `ace_foundational_yoga_routine` | Observación visual | D |
| `yoga_mountain` | `222c31020894` | Sin discrepancia evidente en la muestra. | `ace_foundational_yoga_routine` | Conservado | D |
| `yoga_palm_tree` | `eefc46b969a6` | La ficha indica alternar brazos y el clip muestra ambos elevados. Ajuste pendiente. | `ace_chair_yoga_poses` | Observación visual | D |
| `yoga_savasana` | `e6fa9b815289` | Sin discrepancia evidente en la muestra. | `ace_foundational_yoga_routine` | Conservado | D |
| `yoga_side_angle` | `67efd3b251a7` | Sin discrepancia evidente en la muestra. | `ace_foundational_yoga_routine` | Conservado | D |
| `yoga_supine_twist` | `eaed5c0400b8` | La vista lateral limita la lectura del giro de rodillas y brazos en T. | `ace_foundational_yoga_routine` | Observación visual | D |
| `yoga_tree` | `82f4102add77` | Ambas piernas de apoyo y elevación de brazos visibles. | `ace_foundational_yoga_routine`, `ace_chair_yoga_poses` | Observación visual | D |
| `yoga_triangle` | `1af07afaa384` | Piernas extendidas y mano hacia la espinilla. | `ace_chair_yoga_poses`, `ace_standing_triangle` | MP4 y JPG ajustados | D |
| `yoga_warrior_one` | `7804ab7d9d58` | Talón trasero apoyado y rodilla delantera cerca del tobillo. | `ace_warrior_i`, `ace_foundational_yoga_routine` | MP4 y JPG ajustados | D |
| `yoga_warrior_two` | `ffff37b43d9b` | Sin discrepancia evidente en la muestra. | `ace_foundational_yoga_routine` | Conservado | D |
| `yoga_wide_leg_forward_bend_twist` | `2ff7b65c6347` | La vista lateral oculta parte de la apertura y el giro. | `ace_foundational_yoga_routine` | Observación visual | D |
