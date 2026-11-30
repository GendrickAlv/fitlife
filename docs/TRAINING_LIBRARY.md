# Biblioteca de Entrenar · arquitectura y mantenimiento

Ampliación del módulo Entrenar con un catálogo local de ejercicios, filtros por modalidad, músculo y equipo, plantillas copiables, fichas con demostración animada y selección múltiple para el formulario de rutinas. Es un adelanto acotado de F05 (RF-01, RF-10, RNF-01/02/04/06). La sesión activa, los temporizadores y el registro por serie siguen en F05. [Informe](TRAINING_LIBRARY_REPORT.md) · [Pipeline de medios](EXERCISE_MEDIA_PIPELINE.md) · [Fuentes](EXERCISE_CATALOG_SOURCES.md)

Las 136 fichas del catálogo cuentan con un MP4 y un póster propios. Abre Entrenar, elige Explorar, toca un ejercicio y pulsa Reproducir. Las demostraciones se guardan en los recursos locales de FitLife y comparten el rig 2D y las zonas musculares de las fichas. El filtro de equipo distingue el ciclismo al aire libre y la bicicleta estática. Las pechadas inclinadas figuran con banco como ejemplo de superficie estable elevada. [Revisión del frente D](workstreams/D_LIBRARY.md)

## Cuatro conceptos que no se mezclan

| Concepto | Dónde vive | Se modifica |
|---|---|---|
| **Ejercicio** del catálogo (movimiento canónico) | `assets/exercises/catalog.json` | Solo el equipo, con una nueva versión de la app |
| **Plantilla** (rutina de ejemplo) | `assets/exercises/templates.json` | Igual que el catálogo. Nunca la modifica el usuario |
| **Mi rutina** (plan editable) | Tabla SQLite `routines`, con ejercicios en JSON | El usuario, con el CRUD existente |
| **Entrenamiento registrado** | Tabla SQLite `activities` | El usuario, desde Registro o desde el detalle de una rutina |

Explorar o seleccionar ejercicios no escribe nada. Copiar una plantilla abre el formulario con un borrador. La rutina se crea al pulsar **Crear rutina**, y cancelar o volver no guarda. Ninguna de estas acciones suma sesiones ni progreso de retos.

## Flujo

```mermaid
flowchart TD
    A[Entrenar] --> B[Mis rutinas]
    A --> C[Explorar]
    A --> D[Nueva rutina]
    C --> E[Modalidad: Fuerza, HIIT, Yoga, Calistenia, Cardio, Movilidad]
    C --> S[Buscar ejercicios]
    E --> F[Pestaña Ejercicios: filtros]
    E --> T[Pestaña Rutinas: plantillas]
    F --> H[Ficha del ejercicio]
    S --> H
    H --> I[Añadir a rutina: nueva o existente]
    T --> J[Usar como rutina]
    D --> K[Formulario de rutina]
    I --> K
    J --> K
    K --> L[Añadir: desde la biblioteca o ejercicio propio]
    L --> M[Selección múltiple]
    M --> K
    K --> N[Crear rutina / Guardar cambios]
    N --> B
    B --> O[Detalle de rutina]
    O --> H
    O --> P[Registrar entrenamiento]
```

## Capas

```
assets/exercises/*.json
   └─ ExerciseCatalogRepository      lee los assets (rootBundle), sin red ni SQLite
        └─ ExerciseCatalog            modelos tipados y validate()
             └─ ExerciseCatalogProvider   carga una vez; search(ExerciseFilter); plantillas
                  └─ ExploreView / ExerciseLibraryScreen / ExerciseDetailScreen / TemplateDetailScreen
                       └─ RoutineFormScreen ─ RoutineProvider ─ RoutineRepository ─ SQLite
```

| Archivo | Responsabilidad |
|---|---|
| [`lib/core/training_facets.dart`](../lib/core/training_facets.dart) | Vocabulario controlado: modalidades, músculos, grupos del filtro, zonas, equipo, entornos, dificultad, etiquetas y la correspondencia modalidad → categoría persistida |
| [`lib/data/models/catalog_exercise.dart`](../lib/data/models/catalog_exercise.dart) | `CatalogExercise`, `RoutineTemplate`, `ExerciseMedia`, `CatalogSource`, `ExerciseCatalog.validate()` y `normalizeSearch()` |
| [`lib/data/models/exercise_filter.dart`](../lib/data/models/exercise_filter.dart) | Filtro inmutable y orden de resultados |
| [`lib/data/repositories/exercise_catalog_repository.dart`](../lib/data/repositories/exercise_catalog_repository.dart) | Carga de catálogo, plantillas y manifiesto. Sin manifiesto, la app funciona sin vídeos |
| [`lib/providers/exercise_catalog_provider.dart`](../lib/providers/exercise_catalog_provider.dart) | Estado de carga y error, búsqueda y plantillas por modalidad |
| [`lib/screens/routines/library/`](../lib/screens/routines/library/) | Explorar, biblioteca, ficha, demostración y plantillas |
| [`lib/data/models/routine.dart`](../lib/data/models/routine.dart) | `Exercise` con `catalogExerciseId`, `tracking`, `durationSeconds` y `distanceKm` opcionales |

## Compatibilidad del modelo de rutina

`Exercise` sigue siendo la prescripción del usuario dentro de una rutina. No es la ficha del catálogo.

- Se añadieron cuatro campos opcionales: `catalogExerciseId`, `tracking` (`repetitions`, `duration` o `distance`), `durationSeconds` y `distanceKm`. Las claves históricas `name`, `sets`, `reps`, `weightKg` y `restSeconds` no cambian de nombre ni de tipo.
- Un JSON sin los campos nuevos se lee como repeticiones, igual que antes. Al guardarlo de nuevo, una entrada por repeticiones y sin enlace produce exactamente las mismas claves. Lo comprueba la prueba TR-05.
- Para tiempo y distancia, `reps` vale 0 y no se muestra. Así los segundos o kilómetros no se guardan como repeticiones.
- La rutina guarda una copia del nombre y de los valores. Si una ficha cambia o se retira, la rutina abre igual. El detalle solo ofrece la ficha cuando el ID existe.
- **Sin migración SQL.** Los datos nuevos viven dentro del JSON de la columna `exercises`, el esquema sigue en v1 y no se resembraron datos.
- Las categorías persistidas no cambian: Fuerza, Cardio, HIIT, Flexibilidad, Yoga, Deporte y Otro. Calistenia se guarda como Fuerza y Movilidad como Flexibilidad (`TrainingFacets.routineCategoryFor`). Una plantilla nunca produce una categoría que el selector no admite.

Las calorías de una plantilla copiada quedan en 0. El campo conserva su semántica de estimación y la app no inventa un cálculo a partir del nombre.

## Búsqueda y filtros

- La búsqueda ignora mayúsculas, tildes, guiones y signos. Cada palabra debe aparecer en el nombre o en un mismo sinónimo, así que «pechadas», «flexiones», «push-up» y «PUSH UP» llevan a `strength_push_up`. Los resultados se ordenan por coincidencia exacta, luego por prefijo del nombre, por sinónimo exacto y por contenido.
- Modalidad, grupo muscular, zona corporal, equipo, entorno, dificultad e impacto son facetas independientes que se combinan con Y.
- El grupo muscular compara con los músculos **principales**. «Cuerpo completo» usa la zona `full_body`.
- Equipo admite varias opciones, que se combinan con O. «Sin equipo» significa que solo hace falta peso corporal o una esterilla.
- Los filtros visibles dependen de la modalidad: Fuerza y Calistenia filtran por músculo, Yoga y Movilidad por zona y HIIT por impacto. Equipo, entorno y dificultad están en «Equipo y más».
- El filtro vive en el estado de la pantalla. Abrir una ficha y volver conserva el texto, los filtros, la selección y el scroll. Cuando no hay coincidencias, **Limpiar filtros** borra la búsqueda y los filtros activos y mantiene la modalidad abierta.

## Selección múltiple

Desde el formulario, **Añadir › Desde la biblioteca** abre la biblioteca en modo selección.

- Cada fila tiene un botón de seleccionar con nombre accesible. La ficha también permite añadir o quitar de la selección.
- La barra inferior muestra «Añadir N ejercicios» solo cuando hay selección.
- Las filas que ya están en la rutina indican «Ya está en la rutina». Repetir un ejercicio se permite, porque puede ser otra serie o bloque, y el aviso posterior lo indica con **Deshacer**. No se eliminan duplicados históricos.
- Cada ejercicio entra con sus valores sugeridos, que se editan tocándolo. **Ejercicio propio** abre la hoja manual existente, que ahora permite elegir Repeticiones, Tiempo o Distancia.

## Añadir un ejercicio o una plantilla sin tocar código Flutter

1. Añade la entrada en `assets/exercises/catalog.json` con un `id` estable (`<modalidad>_<nombre_en_inglés>`), solo valores del vocabulario de `training_facets.dart`, de 3 a 5 instrucciones originales, errores frecuentes y al menos una fuente del registro `sources`. Usa `reviewStatus: "draft"` hasta la revisión del equipo.
2. Para una plantilla, añádela en `templates.json` con ejercicios existentes y valores dentro de los rangos del formulario.
3. Ejecuta `flutter test test/training_library_test.dart`. `ExerciseCatalog.validate()` rechaza IDs duplicados, facetas desconocidas, rangos inválidos, fuentes inexistentes o sin uso y referencias rotas de plantillas o medios.
4. Para una demostración, sigue el [pipeline de medios](EXERCISE_MEDIA_PIPELINE.md). El clip toma los músculos de la misma ficha.

Si hace falta una faceta nueva, se agrega en `training_facets.dart` con su etiqueta, y el validador la acepta a partir de ese momento.

## Accesibilidad y diseño

- Usa los tokens de F03 (`AppTheme`, `AppColors.training`), sin tema paralelo. Los listados son filas de texto sin miniaturas, y una marca de reproducción indica qué fichas tienen demostración.
- La leyenda de músculos usa relleno sólido para el principal y rayado para los secundarios, igual que el clip. Los músculos se leen como texto. En la vista frontal se indica qué músculos posteriores no se ven.
- El vídeo nunca se reproduce solo. Arranca con el póster y el botón con texto «Reproducir», sin audio. Se pausa al abrir otra pantalla o al pasar la app a segundo plano, y libera el controlador al salir. Si la plataforma no tiene reproductor (Windows) o la carga no responde en 8 s, queda el póster con un aviso y **Añadir a rutina** sigue disponible.
- La rejilla de modalidades pasa de 3 a 2 columnas con texto ampliado. Las acciones principales usan botones con texto y las de icono tienen tooltip.
