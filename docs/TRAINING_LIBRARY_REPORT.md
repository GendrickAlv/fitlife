# FitLife · Informe de la biblioteca de Entrenar

29 de noviembre de 2026. Trabajo en la rama `feature/training-library-hyperframes`, creada desde `origin/main` en `fda2ef7` (F01–F03 integradas). Encargo: documento de ampliación de Entrenar compartido por el equipo (29/11/2026). Es un adelanto acotado de F05; no completa F05: sesión activa, temporizadores y registro por serie siguen pendientes. [Arquitectura](TRAINING_LIBRARY.md) · [Pipeline de medios](EXERCISE_MEDIA_PIPELINE.md) · [Fuentes](EXERCISE_CATALOG_SOURCES.md)

> Nota de entorno: `AGENTS.md` pide trabajar en la carpeta principal. La rama se trabajó en un directorio vinculado (`git worktree`) junto a la carpeta principal para no alterar la copia local de `main` mientras otros integrantes trabajan; la rama y sus commits son los mismos. Puede revisarse desde la carpeta principal con `git checkout feature/training-library-hyperframes`.

## Resultado

| Entrega | Estado |
|---|---|
| Catálogo local | **136 ejercicios únicos** (por ID). Por modalidad, con solapamientos declarados: Fuerza 68, Calistenia 24, HIIT 17, Yoga 17, Movilidad 16, Cardio 10 (160 pertenencias). Todas las fichas en `reviewStatus: draft`. |
| Plantillas | **16** rutinas de ejemplo copiables, con categorías persistidas válidas. |
| Fuentes | 35 páginas consultadas el 29/11/2026 (ACE, NASM, NHS, CDC). Redacción propia. Limitaciones en [fuentes](EXERCISE_CATALOG_SOURCES.md). |
| Explorar y biblioteca | Entrenar › Mis rutinas / Explorar; modalidades, búsqueda por alias sin tildes, filtros de músculo, zona, impacto, equipo, entorno y dificultad; ficha; plantillas por modalidad. |
| Integración con rutinas | Añadir desde la biblioteca con selección múltiple, ejercicio propio con repeticiones/tiempo/distancia, «Añadir a rutina» desde la ficha, «Usar como rutina» desde plantilla, enlace a la ficha desde el detalle de rutina. Nada se guarda sin confirmar. |
| Demostraciones | **32 clips reales renderizados con HyperFrames 0.9.107** (al menos uno por modalidad), 540 × 540, H.264 Main, sin audio, 6–8 s. Total 1,18 MB de vídeo y 0,22 MB de pósteres. Ningún clip es fallback ni reutiliza otro ejercicio. |
| Compatibilidad | Sin migración SQL; JSON antiguo de rutinas se lee y se vuelve a escribir igual (D-15). |

## Verificación

Flutter 3.50.1 / Dart 3.14.0 en Windows 11, con `FLUTTER_WINDOWS=false` en la CLI como en F03.

| Comprobación | Resultado |
|---|---|
| Regresión de entrada en `fda2ef7` | `flutter analyze` sin incidencias; `flutter test` 81 de 81. |
| `flutter pub add video_player` | Solo añade 7 paquetes nuevos al lock; no cambia versiones existentes. |
| `dart format` | Sin cambios pendientes. |
| `flutter analyze --no-pub` | PASS, sin incidencias. |
| `flutter test --no-pub` | PASS, **103 de 103** (81 previas + 22 nuevas en [training_library_test.dart](../test/training_library_test.dart)). |
| `flutter build web --no-pub` | PASS. |
| `git diff --check` | PASS. |
| `node scripts/build.mjs --validate` | 32 de 32 OK: longitud de huesos constante (máx. 0,38 px), apoyos declarados sin deslizar (0 px), bucle cerrado (0 px), todo dentro del encuadre. |
| `hyperframes check` por clip | 32 de 32 `ok: true`, 0 errores de lint, runtime, layout, contraste o craft. |
| Revisión visual de fotogramas | Hojas de contacto de inicio, fases y póster revisadas para los 32 clips. |
| Prueba manual en navegador (build web, 360 dp, claro y oscuro) | Explorar, filtro Fuerza › Pecho, búsqueda «push-up» y «flexiones», ficha con reproducción real del MP4 (6 s, bucle, silenciado), pausa al abrir otra pantalla, añadir a rutina existente y cancelar sin escribir, copiar plantilla y crear rutina, selección múltiple con filtro «Sin equipo». |
| `flutter build apk --debug` | **NO EJECUTADO**: este equipo no tiene Android SDK. El build de F03 se hizo en otro equipo; repetirlo allí. |
| Reproducción en Android | **NO EJECUTADO** por la misma causa. Pendiente comprobar el MP4 en un teléfono o emulador (perfil H.264 Main 3.1 elegido por compatibilidad). |
| TalkBack, IME real, tamaño de APK antes/después | **NO EJECUTADO**; requiere Android. |

Casos del encargo cubiertos por pruebas automáticas: TR-01 (catálogo, manifiesto, archivos de medios y pubspec), TR-02 (alias, mayúsculas, tildes; Fuerza + Pecho + sin equipo; facetas independientes; yoga por tiempo), TR-03 (selección de dos, conservar búsqueda y selección al volver de la ficha, no guarda), TR-04/TR-07 (crear desde la biblioteca, doble pulsación guarda una vez), TR-05/TR-08 (JSON y fila SQLite antiguos, tiempo y distancia, ID retirado), TR-06 (dos copias independientes de una plantilla), TR-07 (cancelar copia no escribe), TR-09 (ficha usable cuando el vídeo no se reproduce), TR-10 (320 dp con texto al 200 % en claro y oscuro, sin excepciones), TR-11 (la suite previa completa sigue pasando). TR-12 (rendimiento en Android) queda pendiente.

## Demostraciones por ejercicio

«Generado y comprobado» = renderizado, validado cinemáticamente, `hyperframes check` OK y fotogramas revisados. «Revisión técnica» = validación por el equipo o un profesional; **pendiente en todos**. Ninguno se ha reproducido aún en Android.

| ID | Ficha | Vista | Duración | Tamaño | Estado | Revisión técnica |
|---|---|---|---|---|---|---|
| `calisthenics_incline_push_up` | Pechadas inclinadas (manos elevadas) | lateral | 7.2 s | 48 KB | generado y comprobado | pendiente |
| `calisthenics_knee_push_up` | Pechadas con rodillas apoyadas | lateral | 7.2 s | 36 KB | generado y comprobado | pendiente |
| `cardio_stationary_bike` | Bicicleta estática | lateral | 6 s | 58 KB | generado y comprobado | pendiente |
| `hiit_high_knees` | Rodillas altas | lateral | 6.4 s | 66 KB | generado y comprobado | pendiente |
| `hiit_jumping_jack` | Saltos de tijera | frontal | 6 s | 52 KB | generado y comprobado | pendiente |
| `hiit_mountain_climber` | Escaladores | lateral | 6.4 s | 40 KB | generado y comprobado | pendiente |
| `hiit_squat_jump` | Sentadilla con salto | lateral | 6 s | 42 KB | generado y comprobado | pendiente |
| `hiit_step_jack` | Apertura sin salto | frontal | 8 s | 73 KB | generado y comprobado | pendiente |
| `mobility_kneeling_hip_flexor_stretch` | Estiramiento de flexores de cadera | lateral | 8 s | 21 KB | generado y comprobado | pendiente |
| `strength_barbell_bench_press` | Press de banca con barra | lateral | 8 s | 40 KB | generado y comprobado | pendiente |
| `strength_bird_dog` | Perro de caza | lateral | 8 s | 31 KB | generado y comprobado | pendiente |
| `strength_calf_raise` | Elevación de talones | lateral | 6 s | 22 KB | generado y comprobado | pendiente |
| `strength_crunch` | Abdominales cortos | lateral | 6 s | 21 KB | generado y comprobado | pendiente |
| `strength_dead_bug` | Bicho muerto | lateral | 6 s | 26 KB | generado y comprobado | pendiente |
| `strength_dumbbell_curl` | Curl de bíceps con mancuernas | lateral | 6 s | 21 KB | generado y comprobado | pendiente |
| `strength_dumbbell_hammer_curl` | Curl martillo con mancuernas | lateral | 7 s | 33 KB | generado y comprobado | pendiente |
| `strength_dumbbell_lateral_raise` | Elevaciones laterales con mancuernas | frontal | 7 s | 40 KB | generado y comprobado | pendiente |
| `strength_dumbbell_row` | Remo con mancuerna a una mano | lateral | 7 s | 36 KB | generado y comprobado | pendiente |
| `strength_dumbbell_shoulder_press` | Press de hombros con mancuernas | lateral | 7.2 s | 33 KB | generado y comprobado | pendiente |
| `strength_glute_bridge` | Puente de glúteos | lateral | 7 s | 35 KB | generado y comprobado | pendiente |
| `strength_goblet_squat` | Sentadilla goblet | lateral | 7 s | 49 KB | generado y comprobado | pendiente |
| `strength_lat_pulldown` | Jalón al pecho | lateral | 6 s | 26 KB | generado y comprobado | pendiente |
| `strength_lunge` | Zancada hacia adelante | lateral | 7 s | 51 KB | generado y comprobado | pendiente |
| `strength_plank` | Plancha frontal | lateral | 8 s | 25 KB | generado y comprobado | pendiente |
| `strength_push_up` | Pechadas | lateral | 6 s | 41 KB | generado y comprobado | pendiente |
| `strength_romanian_deadlift` | Peso muerto rumano con mancuernas | lateral | 7 s | 45 KB | generado y comprobado | pendiente |
| `strength_side_plank` | Plancha lateral | lateral | 8 s | 38 KB | generado y comprobado | pendiente |
| `strength_squat` | Sentadilla con peso corporal | lateral | 6 s | 48 KB | generado y comprobado | pendiente |
| `yoga_cat_cow` | Gato-vaca | lateral | 8 s | 23 KB | generado y comprobado | pendiente |
| `yoga_child_pose` | Postura del niño | lateral | 8 s | 33 KB | generado y comprobado | pendiente |
| `yoga_cobra` | Postura de la cobra | lateral | 8 s | 19 KB | generado y comprobado | pendiente |
| `yoga_downward_dog` | Perro boca abajo | lateral | 8 s | 37 KB | generado y comprobado | pendiente |

Limitaciones conocidas del dibujo 2D (para la revisión del equipo): plancha lateral (el antebrazo de apoyo no se puede escorzar), apertura sin salto (en fotogramas fijos se parece al jumping jack; la diferencia es que no hay salto), rodillas altas (ritmo más rápido que el resto), press de hombros (se ve de lado, con el codo algo adelantado), remo con mancuerna (solo un lado), perro boca abajo (talones algo elevados), plancha frontal y flexiones con rodillas (inclinación del cuerpo algo mayor por las proporciones del rig), bicho muerto (encuadre más amplio). Las 104 fichas sin clip muestran «Demostración no disponible» y conservan sus instrucciones.

## Pendientes y decisiones de alcance

- Revisión humana de las 136 fichas y los 32 clips; varias fichas solo tienen una fuente general (ver [fuentes](EXERCISE_CATALOG_SOURCES.md)). Hasta entonces la ficha indica que el contenido es orientativo.
- Android: APK, reproducción, TalkBack, IME, tamaño de APK y tiempos (TR-12).
- Más clips por lotes según la prioridad del equipo; el coste en tamaño es bajo (unos 40 KB por clip).
- Fuera de alcance, sin cambios: sesión activa y temporizadores (F05), favoritos de ejercicios, nutrición, autenticación, sensores. D-10 (escritura confirmada con recarga fallida) sigue en F04.
- Decisiones registradas: D-14 (catálogo en assets), D-15 (extensión compatible de `Exercise`), D-16 (HyperFrames + `video_player`). [Decisiones](DECISIONS.md)

## Capturas

Capturas reales del build web a 360 dp en [screenshots/training_library](screenshots/training_library/), con datos ficticios: Mis rutinas, Explorar (oscuro y claro), Fuerza › Pecho, ficha de pechadas con leyenda e instrucciones, búsqueda por alias, ficha de yoga con zona, filtros de equipo, selección múltiple y formulario con ejercicios añadidos. No son capturas de Android.

## Reproducción

```powershell
flutter pub get --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
flutter build apk --debug --no-pub   # en un equipo con Android SDK
cd media/hyperframes; npm ci; node scripts/build.mjs --validate
```

Para revertir: `git revert` de los commits de la rama. No hay migración de datos; las rutinas creadas con campos nuevos siguen abriéndose en la versión anterior como ejercicios por repeticiones (los campos desconocidos se ignoran).
