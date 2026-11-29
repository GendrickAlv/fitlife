# Informe de Fase 02 · Investigación UX y definición de producto

**Lista para revisión** · 28 de noviembre de 2026

## Base y alcance

La fase 1 se confirmó e integró por avance rápido en `main` local por instrucción del usuario. El commit de integración y base de F02 es `c4dd9aae3d9a452c921d7e15f6589926b8145c85`, descendiente de `52c7d50`. La fase 2 se preparó en la rama `docs/phase-02-product-ux` sobre ese commit. El 29 de noviembre de 2026, su documentación se integró en `main` local por indicación del usuario para continuar desde la carpeta principal `fitlife`. Las propuestas siguen pendientes de aprobación del equipo. La referencia remota local de `origin/main` sigue en `52c7d50`. Se preservaron los cambios locales preexistentes de los tres archivos generados de Windows en la copia de `main`.

El trabajo se centró en código leído, capturas históricas, referencias públicas y entregables de diseño. Se mantuvo el alcance acordado de investigación. Se verificaron las rutas actuales, estados, formularios y persistencia desde el código. La app no se volvió a abrir ni se abrió el emulador para F02. Los resultados de Android de [F01](PHASE_01_REPORT.md) se atribuyen a esa fase.

### Fuentes inspeccionadas

- [Reglas del repositorio](../AGENTS.md), [README](../README.md), [contrato](CONTRACT.md), [informe F01](PHASE_01_REPORT.md), [manifest de Flutter](../pubspec.yaml) y [lock](../pubspec.lock).
- Se buscaron `docs/FITLIFE_ROADMAP.md` y `docs/FASE_01_CODEX.md`. Esas dos rutas no existen en el repo. Se consultaron las copias externas adjuntas `FITLIFE_ROADMAP.md` y `FASE_01_CODEX.md`, junto con `FASE_02_CODEX.md`. Las copias externas conservan su ubicación.
- Se inspeccionaron [rutas](../lib/core/routes.dart), [shell](../lib/screens/shell/home_shell.dart), [pantallas](../lib/screens/), [providers](../lib/providers/), [modelos](../lib/data/models/), [repositorios](../lib/data/repositories/), [esquema](../lib/data/database/app_database.dart) y [pruebas](../test/). Se revisaron cinco [capturas históricas](screenshots/) como referencia visual.
- Fuentes primarias y públicas de Hevy, FatSecret, RUNSTAR, Apple, Fitia, Flutter, Nielsen, W3C, Android, USDA y Open Food Facts enlazadas en [investigación](UX_RESEARCH.md), [plan de pruebas](TEST_PLAN.md) y [bocetos](ux/WIREFRAMES.md). Las observaciones de apps externas son documentales.

## Entregables

| Documento | Contenido y estado |
|---|---|
| [Visión](PROJECT_VISION.md) | Perfiles hipotéticos, alcance, prioridades, propuesta de valor y riesgos. Lista para revisión. |
| [Requisitos](REQUIREMENTS.md) | Inventario acreditado al código, RF-01–RF-14, RNF-01–RNF-06, criterios, casos CRUD, reglas, pruebas y rúbrica de 30 puntos. Listos para revisión. |
| [Investigación UX](UX_RESEARCH.md) | Recorrido estático, diez hallazgos, cinco referencias, revisión de opciones de nutrición y fuentes. Faltan observación actual con dispositivo y tiempos/participantes. |
| [Flujos](USER_FLOWS.md) | Mapa actual y candidato, cinco rutas nombradas, pestañas, pantallas por constructor, nueve flujos y estimaciones. Listos para revisión. |
| [Bocetos](ux/WIREFRAMES.md) | Pantallas y estados, dos jerarquías para Hoy y Entrenar, tres direcciones visuales y contrastes calculados. Listos para comparar. |
| [Plan de pruebas](TEST_PLAN.md) | U01–U08, accesibilidad, SUS, métricas y plantillas vacías. Listo para ejecutar con el equipo. |
| [Decisiones](DECISIONS.md) | Alternativas, motivos, fases, riesgos y aprobadores. Decisiones de producto pendientes de revisión. |
| Este informe | Estado Git, verificaciones y traspaso. Disponible desde el README. |

## Hallazgos principales

1. Los accesos rápidos aparecen debajo de métricas y tarjetas. Probar el registro de agua como acción inicial medible.
2. El atajo de agua no ofrece Deshacer en la confirmación actual. Proponer una corrección desde el mismo contexto y distinguir guardado de recarga.
3. Historial usa un gesto para borrar. Agregar acceso con texto conserva la operación para quienes no descubren el gesto.
4. Los gráficos con interacción táctil se complementan con resumen y lista de datos. El peso requiere dirección neutral y unidades visibles.
5. Más concentra rutas que podrían perderse en una reorganización. La alternativa de cuatro pestañas conserva vías a Ajustes, Acerca de, Pasos y Retos.
6. El registro desde una rutina ya guarda actividades. El entrenamiento activo, series y borradores se cuentan como alcance de F05.
7. La diferencia entre acelerómetro, contador nativo y entrada manual requiere prueba física. La nutrición es opcional y depende de la cobertura dominicana, términos y operación offline.

## Comandos y evidencia

| Comprobación | Resultado |
|---|---|
| `git status --short --branch`, `git worktree list`, `git branch --show-current`, `git rev-parse HEAD`, `git log` | Código 0. F02 parte del commit integrado en `main`. El diff de fase 2 fue documental. |
| `git merge --ff-only chore/phase-01-stabilization` | Código 0. Avance local `52c7d50 → c4dd9aa`. |
| `flutter pub get --enforce-lockfile` | Código 0 usando `$env:FLUTTER_WINDOWS = 'false'` solo en el proceso. `git diff --exit-code -- pubspec.lock` dio 0. |
| `flutter analyze --no-pub` | Código 0. Sin incidencias, 37,3 s en la salida. |
| `flutter test --no-pub --reporter expanded` | Código 0. 68 pruebas pasaron. Esta es una ejecución nueva de F02. |
| `git diff --check`, `git diff --stat`, `git status --short` y revisión de archivos nuevos | Diff limitado al enlace del README y ocho documentos nuevos. Producción, pruebas, plataforma y dependencias fuera del diff. |
| Referencias relativas, IDs, rutas y bloques de diagramas | Validación local de referencias, cobertura y estructura. Se revisó la sintaxis básica de Mermaid. El render visual queda pendiente por falta de un renderizador local en el proyecto. |
| App en dispositivo, APK, pruebas con usuarios o llamadas a APIs de nutrición | No ejecutadas en F02. Los resultados previos de Android están en F01 y los requisitos de prueba futura en el plan. |

## Traspaso a F03

**Propuesta para revisar.** Comparar la navegación de cuatro destinos y la jerarquía de Hoy con la base. Llevar a la primera maqueta la dirección A, verde bosque/marfil con cifras legibles. Mantener B y C para comparar énfasis y simplicidad. El equipo decide después de revisar descubrimiento y accesibilidad.

| Prioridad | Componente o flujo | Criterio de entrada o aceptación propuesto |
|---|---|---|
| 1 | Barra inferior con texto, encabezado, Perfil y ajustes | Verificar todas las rutas de la tabla, retorno al origen y descubrimiento U08. |
| 2 | Acción +250 ml, resumen del día y accesos a peso y pasos | U01 con una sola toma y U02 con entrada visible. Conservar providers y comportamiento existente mientras se diseñan las correcciones de F04. |
| 3 | Filas y menús de acción, campos, estados vacío/carga/error y mensajes | Probar texto ampliado, foco, claridad de guardado y alternativa textual al gesto. Separar estado visual de la corrección de datos en F04. |
| 4 | Tema claro/oscuro y estilos de lectura | A01–A06. Comprobar contraste compuesto y que el foco se vea. Acordar valores finales tras revisar elementos reales. |
| 5 | Entrenar y Registro, con continuidad de filtros, favoritos e histórico | Conservar el acceso actual y usar U06/U07 como regresión. Reservar sesión activa y biblioteca para F05. |

La deuda de recarga/escritura queda para F04 y la de rollover/sensor físico para F06. F01 conserva M04/M05/M10/M11 parciales. Las tareas con voluntarios y los tiempos están pendientes. La preevaluación nutricional no selecciona una API.

## Checklist de revisión

- [x] Git, alcance y relación con F01 comprobados.
- [x] Requisitos obligatorios y avanzados trazados a fases, pruebas y demo.
- [x] Auditoría estática y benchmark con fuentes y límites.
- [x] Mapa de rutas, flujos, bocetos y tres alternativas.
- [x] Protocolo de usabilidad, accesibilidad y captura vacía.
- [x] Deuda, riesgos y decisiones registrados.
- [ ] Equipo aprueba navegación, dirección visual, recorte de F05 y revisión de evidencia.
- [ ] Responsable académico confirma autenticación/API externa, plazo e integrantes. Equipo acuerda dispositivo, responsables y alcance nutricional condicional.

Para la defensa, usar Visión para explicar a quién sirve, Requisitos para enlazar la rúbrica con evidencia, Flujos y Bocetos para explicar una decisión de interacción y el Plan para mostrar cómo se comprobará antes de implementarla.
