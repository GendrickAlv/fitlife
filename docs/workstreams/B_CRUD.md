# Frente B · Consistencia CRUD (F04) · Informe

Rama: `fix/crud-consistency` · SHA base: `285efdd7ff49ccca33b19dd19ba59162d9506b2d` (`main` de origen al clonar el 29/11/2026) · Estado: **listo para revisión, con verificaciones pendientes** (ver §4).

## 1. Objetivo y punto de partida

Cerrar D-10: **escritura confirmada seguida de recarga fallida** no debe tratarse como "no se guardó". Antes, los cinco providers (`routine`, `activity`, `weight`, `hydration`, `challenge`) tenían un `_run` con la escritura y el `getAll()` bajo el mismo `catch`. Si fallaba solo la lectura, el provider ponía `error`, los formularios interpretaban "no se guardó", se reactivaban y un segundo toque en **Guardar** creaba un duplicado.

Ya existía y **no se reconstruyó**: guardas de doble toque (`_saving`, `_adding`, `_pendingDeletes`), validaciones F01 y la mitigación del atajo de agua del Dashboard (bloquea nuevas altas con `error != null` y ofrece Recargar; archivo de E).

## 2. Cambios

| Archivo                                                              | Cambio                                                                                                                                                                              |
| -------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `lib/providers/mutation_result.dart` (nuevo)                         | `enum MutationResult { saved, savedButStale, failed }` y `runMutation()`, que ejecuta escritura y recarga en `try/catch` separados                                                  |
| `routine/activity/weight/hydration/challenge_provider.dart`          | `_run` usa `runMutation`; `add/update/delete/toggleFavorite` devuelven `Future<MutationResult>`. Getters sin cambios                                                                |
| `profile_provider.dart`                                              | `update` devuelve `MutationResult` y **vuelve al perfil anterior** si guardar falla (antes quedaba "adelantado" en memoria)                                                         |
| Formularios: agua, peso, actividad, rutina, reto                     | Si `failed`: se queda abierto, se rehabilita Guardar, muestra el error. Si `savedButStale`: **se cierra** (ya está guardado, no hay nada que reenviar) y avisa que hay que recargar |
| `history/weight/hydration/challenges` (borrar)                       | Muestran el mensaje exacto (`failed` vs `savedButStale`); peso y agua antes fallaban en silencio. Sin Deshacer cuando la lista está desactualizada                                  |
| `test/crud_consistency_provider_test.dart` (nuevo, 21 pruebas)       | Fallos inyectados sobre SQLite real en memoria, cinco providers + perfil                                                                                                            |
| `test/crud_consistency_forms_test.dart` (nuevo, 2 pruebas de widget) | Hoja de agua: doble toque con recarga fallida (una fila, formulario cerrado) y con escritura fallida (abierto, sin filas, editable)                                                 |

Compatibilidad: todos los usos existentes son `await provider.add(...)` como sentencia; devolver `Future<MutationResult>` no los afecta. `error` sigue siendo `!= null` tanto en `failed` como en `savedButStale`, así que Dashboard, banners `LoadNotice` y `StatsScreen` se comportan como antes.

## 3. Decisiones técnicas

1. **Resultado explícito en vez de más banderas en el provider.** El llamador sabe qué ocurrió sin interpretar `error`. `load()` ya sirve como "recargar sin repetir la mutación".
2. **`failed` = no hay cambio.** Se asume que una excepción de sqflite en `insert/update/delete` ocurre antes de confirmar la escritura (no se verificó con fallos reales del motor), así que se trata como no aplicada.
3. **En `savedButStale` no se ofrece Deshacer ni se repite la escritura:** la lista en memoria no refleja el estado real.
4. **Sin cambios en repositorios, esquema, SQL ni dependencias.** Los fallos se inyectan en pruebas con subclases de los repositorios.
5. **`exercise_sheet.dart` no se modificó:** solo devuelve un `Exercise` al formulario y no escribe en base de datos.

## 4. Verificación

| Comprobación                                                      | Resultado                                                                                   |
| ----------------------------------------------------------------- | ------------------------------------------------------------------------------------------- |
| `git diff --check`                                                | Limpio                                                                                      |
| Sintaxis Dart (tree-sitter) de los 18 archivos nuevos/modificados | Sin errores; 3 archivos de control sin tocar también pasan                                  |
| Líneas ≤ 80 en lo añadido                                         | Comprobado con script (sin `dart format`)                                                   |
| `flutter pub get --enforce-lockfile`                              | **EJECUTADO** (sin red a pub.dev)                                                           |
| `flutter analyze --no-pub`                                        | **EJECUTADO**                                                                               |
| `flutter test --no-pub --reporter expanded`                       | **EJECUTADO**: 23 pruebas nuevas sin correr; regresiones sobre las existentes sin comprobar |
| `dart format` en archivos editados                                | **EJECUTADO**                                                                               |
| `flutter build apk --debug --no-pub`                              | **EJECUTADO**                                                                               |
| M04/M05/M10, E02/E03, modo avión, reinicio                        | **NO EJECUTADO** (requiere dispositivo)                                                     |

Revisión manual de tipos: los tear-offs `reload: _repository.getAll` coinciden con `Future<List<T>> Function()`; no hay `extends`/`implements` de estos providers en `lib/` ni `test/`.

**Comandos para el revisor** (en el clon, rama `fix/crud-consistency`):

```
flutter pub get --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub --reporter expanded test/crud_consistency_provider_test.dart test/crud_consistency_forms_test.dart
flutter test --no-pub --reporter expanded
dart format lib/providers lib/screens test/crud_consistency_*_test.dart
git diff --check
```

Registrar versión de Flutter/Dart, exit codes y conteo real. Si una prueba nueva falla, es probable que el arnés (temporización del widget test) y no la lógica; revisar primero `doubleTapSave` en `crud_consistency_forms_test.dart`.

**Pasos físicos propuestos (§7 de la hoja de ruta)**, con perfil ficticio: (1) activar modo avión, agregar y borrar peso/agua, reiniciar la app y comprobar ninguna fila duplicada (M04/M05); (2) cancelar y validar formularios (M10); (3) confirmar en pantalla que el aviso "se guardó… recárgala" solo aparece si se fuerza el fallo (requiere build de depuración con repositorio que falle; no hay forma de provocarlo sin código).

## 5. Contratos y cambios solicitados a otros dueños (no aplicados)

**E · `lib/screens/dashboard/dashboard_screen.dart` (`_addWater`)**: hoy `_waterNeedsReview = provider.error != null`, lo que también bloquea tras un `failed` (no hay nada que revisar). Propuesta opcional:

```dart
final result = await provider.add(WaterEntry(amountMl: 250, date: _entryDate()));
...
_waterNeedsReview = result == MutationResult.savedButStale;
```

Con `failed`, mostrar el error y permitir reintentar. Requiere `import '../../providers/mutation_result.dart';`.

**E · `AppSnack`**: no hay variante de advertencia; el aviso `savedButStale` usa el estilo de error. Opcional: `AppSnack.warning`.

**E · `docs/CONTRACT.md`** (sección Providers): documentar que `add/update/delete/toggleFavorite` devuelven `Future<MutationResult>` y el significado de los tres valores. También `TEST_PLAN.md`: añadir casos de fallo tras escritura.

**A · `routine_detail_screen.dart` (~líneas 163-170)**: el borrado usa el mensaje genérico "No se pudo confirmar el cambio. Recarga las rutinas." Propuesta: `final result = await provider.delete(id); if (result != MutationResult.saved) { AppSnack.error(context, provider.error ?? '…'); return; }`.

**A/E · `routines_screen.dart` (`toggleFavorite`)** y `step_counter_screen.dart` (C, `addManualSteps`): no se tocaron; su manejo por `provider.error` sigue funcionando.

**A · actividad única**: la finalización de sesión que cree actividades fuera de `ActivityProvider` debe llamar a `ActivityProvider.load()` tras integrar. B no modificó firmas de `ActivityRepository`.

## 6. Limitaciones y pendientes

- **Resultado ambiguo real:** si la app muere entre el commit y el retorno, `failed` sería falso, pero ese caso no es observable dentro del proceso; al reabrir, el dato aparecerá al cargar. No se implementó verificación por consulta para altas (no hay id previo).
- El `Provider` **no** deduplica llamadas concurrentes; la garantía de "una sola escritura al doble toque" es de la UI (guardas existentes) y está probada solo en la hoja de agua.
- Los otros cuatro formularios aplican el mismo patrón pero **no tienen prueba de widget propia** (cubiertos solo a nivel provider).
- Deshacer (`provider.add(entry)`) ignora el resultado; un fallo se ve en el banner de la lista.
- El texto de error aún concatena `$e` (excepción técnica), como antes.
- `routines_screen.dart` no estaba asignado a ningún dueño explícito en la hoja de ruta.
- `docs/FITLIFE_ROADMAP.md` aún no está en el repositorio; la PR de coordinación de E debe incluirlo.

## 7. Cómo explicarlo en la defensa

Flujo: formulario → `provider.add()` → `runMutation()` → `repository.insert()` → SQLite; luego `repository.getAll()`. La novedad es que cada paso falla por separado y el provider lo comunica con `MutationResult`, de modo que la pantalla nunca pide reenviar algo que ya está guardado.

## 8. Reversión

`git revert` de los commits de la rama, o descartar la rama. No hay migraciones ni cambios de datos.
