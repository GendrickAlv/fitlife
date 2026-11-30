# Informe del frente C — Pasos fiables (F06)

Rama: `fix/steps-reliability` · Integrante C · 30/11/2026

> **Estado: en revisión. `flutter analyze` y `flutter test` (135/135) pasan en Windows; prueba física M09 parcial en Xiaomi 2201116SG (sección 6 bis).**
> Resultados con Flutter en la sección 5 bis, emulador en 5 ter y teléfono real en 6 bis.
> La sección 5 describe la verificación inicial en un entorno sin Flutter; se conserva como historial.

## 1. Objetivo y alcance

Hacer fiable el conteo de pasos (D-11 de la hoja de ruta) sin cambiar la API pública que usan Hoy, retos y estadísticas.

Archivos editados (todos del frente C):

| Archivo | Cambio |
|---|---|
| `lib/providers/step_provider.dart` | Reescrito por dentro; API pública conservada (ver 3) |
| `lib/data/repositories/step_repository.dart` | Método nuevo `addSteps(dayKey, delta)`; el resto intacto |
| `lib/screens/sensors/step_counter_screen.dart` | Resultado real del guardado manual, aviso con conteo activo, texto de límites |
| `test/steps_reliability_provider_test.dart` | Nuevo (21 pruebas) |
| `test/steps_reliability_screen_test.dart` | Nuevo (2 pruebas de widget) |

No se tocó: `app_database.dart` (sin migración), `pubspec.yaml`/`pubspec.lock`, Android nativo, `app.dart`, Hoy, retos, estadísticas ni los tests compartidos.

## 2. SHA base y final

- SHA base real del equipo: `fcf9c23` (Merge PR #1 `fix/ui-accessibility`). El parche se aplicó limpio sobre él.
- El ZIP `fitlife-main` no traía `.git`; la base local que se menciona abajo fue solo para preparar el parche.
- Para poder trabajar en una rama se creó un repositorio local: base `645d722e1a62fb3e72499ed1d1bc582810dead0d` (snapshot del ZIP + `docs/FITLIFE_ROADMAP.md`).
- **Ese SHA no existe en el repositorio remoto.** Hay que aplicar el diff de la rama sobre el SHA acordado del equipo (`git format-patch` o copiar los 5 archivos; no hay solapamiento con otros dueños).

## 3. Qué se encontró y cómo se resolvió (D-11)

Estado inicial verificado leyendo el código (no reproducido en dispositivo):

| Riesgo en el código original | Qué pasaba | Solución |
|---|---|---|
| `_registerStep` se lanzaba sin esperar y compartía estado con `_rollDayIfNeeded`/`_persist` | Un paso cerca de medianoche podía contarse en el día equivocado o pisarse con el guardado | Cada paso se suma de forma **síncrona** en el día de su propio instante; ningún `await` entre detectar y contar |
| `_persist` hacía `upsert` con el total absoluto en memoria | Un total viejo podía sobrescribir uno más nuevo (recarga, cambio de día, guardado lento) | Se guardan **incrementos por día** con `addSteps` (`UPDATE steps = steps + ?`, o `INSERT` si no hay fila; sin transacción) |
| `load()` reemplazaba `_todaySteps` con lo de la base | Recargar con la pantalla abierta descartaba hasta 19 pasos sin guardar | `load()` guarda lo pendiente antes de recargar, y el total es siempre guardado + pendiente |
| `stop()` con pasos en vuelo | Podía terminar antes de que el último paso se registrara | Los pasos ya están contados al llegar el evento; `stop()` espera el guardado en curso y guarda |
| Guardado y recarga en el mismo `try` | Un fallo de recarga se mostraba como "no se pudo guardar" aunque se guardó | Tras guardar se suma el incremento al historial en memoria; ya no se relee la lista tras cada guardado |
| Fallo de guardado | El error quedaba pegado y el paso en un estado ambiguo | El incremento se conserva y se reintenta; error de guardado y de carga separados |
| `notifyListeners` tras `dispose` | Excepción con guardados pendientes | Guard `_disposed`; el resultado manual ya no depende del `notify` |
| Fila de hoy sin cargar (`start()` sin `load()`) | El `upsert` reemplazaba el total del día | Con incrementos ya no se reemplaza nada |

API pública conservada: `todaySteps`, `history`, `stepsInRange(from, to)` (sigue siendo `[from, to)`), `start()`, `stop()`, `load()`, `isTracking`, `isSupported`, `isLoading`, `error`, `addManualSteps`.
Cambios visibles (revisar por si afectan a otros):

- `addManualSteps` ahora devuelve `Future<bool>` (antes `Future<void>`); es compatible con quien solo hace `await`.
- Nuevos: `flush()`, `flushInterval` (constructor, 30 s por defecto), `maxManualSteps`.
- `stop()` ya no crea una fila de 0 pasos si no se contó nada.
- `todaySteps` depende del reloj: pasada la medianoche sin pasos nuevos devuelve 0, no el total de ayer.
- Un paso no se asigna a otro día aunque el guardado ocurra después de medianoche.

## 4. Decisiones técnicas

1. **Manual vs sensor.** Se suman en el mismo total diario: son fuentes independientes y no hay forma de saber si coinciden. Para no sumar dos veces lo mismo, la pantalla avisa (con conteo activo, en el diálogo) que se agreguen solo los pasos que el sensor no contó, y lo explica en "Cómo se cuentan los pasos". Detectar duplicados de verdad exige guardar el origen (ver 8).
2. **Registro manual atómico.** Si falla guardar, no se aplica nada y se puede reintentar sin riesgo de duplicar.
3. **Sin temporizadores nuevos.** El guardado por tiempo se evalúa al llegar un paso (`flushInterval`), además de cada 20 pasos. Esto evita pruebas con temporizadores pendientes.
4. **Sin cambios de SQLite.** `step_records(day UNIQUE, steps)` no cambia. `addSteps` hace `UPDATE ... SET steps = steps + ?` y, si no hay fila, `INSERT`; si el `INSERT` choca con una fila recién creada, repite el `UPDATE`. Cada llamada suma una vez o no escribe nada. No se usa `UPSERT` de SQL (SQLite antiguos de Android) **ni transacción** (ver 5 bis).
6. **Sin cola compartida.** Una primera versión serializaba todo con una cadena de `Future`. Se quitó: en las pruebas de widgets de otros integrantes, esa cadena y la transacción dejaban la base bloqueada. Ahora solo hay un guardado del sensor a la vez (si se pide otro, el que está en curso repite al terminar), y los manuales escriben directamente; los incrementos son sumas, así que el orden no altera el total.
7. **Manual en curso visible.** Mientras se guarda un registro manual, `todaySteps` ya lo muestra; si falla, se retira y la función devuelve `false`.
5. **No se ajustó el algoritmo de picos** (umbral 11,5 m/s², rearme 10,5, 300 ms). Sin datos físicos no hay base para tocarlo.

## 5. Qué se ejecutó realmente

| Verificación | Resultado | Alcance / límites |
|---|---|---|
| `dart format` sobre los 5 archivos editados | OK (exit 0) | Dart SDK 3.14.1 (conda-forge). Avisa de que no resuelve `flutter_lints` (no hay paquetes); el formateo es válido |
| Análisis estático (`dart analyze`) de provider, repositorio y prueba | **No issues found** | Solo en un entorno aislado con *stubs* de `flutter`, `sensors_plus` y `sqflite`. **No** es `flutter analyze` del proyecto y no cubre `step_counter_screen.dart` ni las pruebas de widget |
| 21 pruebas de `steps_reliability_provider_test.dart` | **21 PASS / 0 FAIL** | Código real de provider y repositorio contra un `sqflite` **en memoria** y un mini-runner propio. **No** es `flutter test` ni SQLite real |
| 6 pruebas de `StepProvider` ya existentes (`step_provider_test.dart` completo + 2 de `providers_test.dart`) contra el código nuevo | **6 PASS / 0 FAIL** | Mismo entorno aislado |
| Mutaciones para comprobar que las pruebas detectan los fallos | 5 de 5 detectadas | Guardar con el día del reloj de guardado, que `load()` descarte pendientes, que un fallo descarte el incremento, quitar el guard de `dispose`, que `stop()` no guarde: cada una hace fallar 1–10 pruebas |

Detalle de las 21 pruebas: medianoche (paso a las 23:59:59, pasos a ambos lados, guardado lento), `stop()` con menos de 20 pasos, muestras tras detener, recarga durante el conteo, guardado cada 20 pasos y por tiempo, fallo de guardado y reintento sin duplicar, manual (suma, sin sensor, fallo, rango, simultáneos, junto al sensor), `stepsInRange` con pendientes, reinicio, `start()` sin `load()`, `dispose` con guardados pendientes, y `addSteps`.

## 5 bis. Resultados reales con Flutter (Windows, 30/11/2026)

Base `fcf9c23`, Flutter 3.50.1, Dart 3.14.0, rama `fix/steps-reliability`.

| Comando | Resultado |
|---|---|
| `git apply --check` del parche | OK, sin conflictos |
| `flutter pub get --enforce-lockfile` | OK (*Got dependencies!*) |
| `flutter analyze --no-pub` | **No issues found!** |
| `flutter test` de las 2 pruebas nuevas (1.ª versión) | 22 de 23: falló una prueba **propia** que buscaba "pasos agregados" y encontraba un texto fijo de la pantalla. Se corrigió a "40 pasos agregados" → **23 de 23** |
| `flutter test --no-pub` (suite completa, 1.ª versión) | **3 pruebas de otros quedaron colgadas 10 min**: `dashboard_screen_test` (sincroniza hoy al cambiar de día), `sensors_settings_test` (cuenta pasos con acelerómetro falso; sin acelerómetro ofrece pasos manuales). Aviso: *database has been locked for 10s*. Causa: la transacción de `addSteps` y la cola de `Future` del provider no avanzaban dentro del tiempo simulado de las pruebas de widgets. **Era un defecto del cambio de C, no de esas pruebas** |
| Corrección (2.ª versión) | `addSteps` sin transacción; provider sin cola compartida |
| `flutter test` de `sensors_settings_test` + `dashboard_screen_test` (2.ª versión) | **21 de 21** (antes 3 colgadas) |
| `flutter test` de las 2 pruebas nuevas (2.ª versión) | **23 de 23** |
| `flutter analyze --no-pub` (2.ª versión) | **No issues found!** |
| `flutter test --no-pub` suite completa (2.ª versión) | **135 de 135, All tests passed!** Queda un aviso previo en `stats_screen_test.dart` (toque fuera de pantalla en un gráfico); no es de C y no hace fallar la prueba |

## 5 ter. Pruebas manuales en emulador (30/11/2026)

Emulador Android Pixel 10 Pro XL (android-x64), app ejecutada con `flutter run` desde la rama `fix/steps-reliability` (commit `a18ae1a`). **No sustituye la matriz M09**: el emulador no camina y su acelerómetro es virtual.

| # | Prueba | Resultado observado |
|---|---|---|
| E1 | Agregar pasos a mano | 820 + 8.000 = 8.820 y luego +20 = 8.840: suma exacta ✅ |
| E2 | Cerrar la app por completo y volver a abrir | El total se conserva ✅ |
| E3 | Abrir "Agregar pasos" con el conteo activo | Aparece el aviso "agrega solo los pasos que no se hayan contado" ✅ |
| E4 | Cambiar la hora a 23:58 y pasar las 00:00 | Hoy (1 dic) empieza en 0; 30 nov conserva sus pasos en "Ver valores" ✅ |
| E5 | Conteo activo moviendo el teléfono virtual de lado a lado (Extended controls → Virtual sensors) | Se detectan pasos al mover el eje X del acelerómetro virtual: 30 nov pasó de 8.840 a 8.845, y tras medianoche se contaron 11 pasos asignados a 1 dic ✅ (solo comprueba detección y día; no mide precisión) |

## 6. Qué NO se ejecutó (pendiente de quien tenga Flutter)

Ya ejecutados en Windows: ver 5 bis. Pendiente: `flutter build apk --debug --no-pub` y la matriz M09.

```
flutter pub get --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
git diff --check
flutter build apk --debug --no-pub
```

Puntos de atención al correrlos:

- Las 2 pruebas de `steps_reliability_screen_test.dart` **no se han ejecutado nunca**; pueden necesitar ajustes (p. ej. tiempos de `pump` o el texto del `SnackBar`).
- Regresión de la suite completa (los 103 reportados antes) sin ejecutar. Las pruebas existentes de pasos sí pasan en el entorno aislado, pero `sensors_settings_test`, `dashboard_screen_test`, `challenges_screens_test` y el resto de `providers_test` no se pudieron correr.
- `addSteps` contra SQLite real solo se ejecuta dentro de `flutter test` (sqflite_common_ffi); la 2.ª versión aún no se ha corrido ahí.
- `dart format` de los archivos en el SDK de Flutter del equipo, por si difiere.

## 6 bis. Matriz física M09 (30/11/2026)

Dispositivo prestado: Xiaomi modelo `2201116SG`, Android 13 (API 33). Build: `app-release.apk` compilado con `flutter run --release` desde la rama `fix/steps-reliability` (commit `a18ae1a`) e instalado a mano (la instalación por USB de Xiaomi pedía SIM). Perfil de prueba con datos ficticios. Pasos reales contados a mano por el integrante C.

| Caso | Condición | Pasos reales | Pasos de la app | Resultado |
|---|---|---|---|---|
| 1 | Caminata, teléfono en la mano | 51 | 60 | +9 (≈ +18 %): sobreconteo |
| 2 | Caminata, teléfono en el bolsillo | 49 | 55 | +6 (≈ +12 %): sobreconteo |
| 3 | Reposo sobre la mesa con el conteo activo | 0 | 0 | OK |
| 3b | Golpes sobre la mesa con el conteo activo | — | +1 por golpe | Falso positivo esperado del detector de picos |
| 4 | Detener y reiniciar el conteo | | | NO EJECUTADO |
| 5 | Cruzar medianoche contando (en teléfono real) | | | NO EJECUTADO (verificado solo en emulador, E4/E5) |
| 6 | Cerrar la app y reabrir | — | Mismo total | OK: se conservan los pasos guardados |
| 7 | Pantalla apagada / app en segundo plano | | | NO EJECUTADO |
| 8 | Manual + sensor activos a la vez | | | NO EJECUTADO en teléfono real (verificado en emulador, E1/E3) |
| 9 | Dispositivo sin sensor o permiso denegado | | | NO EJECUTADO |

Conclusión con los datos disponibles: dos caminatas cortas (51 y 49 pasos) muestran **sobreconteo de +12 % a +18 %** (mayor con el teléfono en la mano, probablemente por el balanceo del brazo) y sensibilidad a golpes; en reposo no cuenta pasos. Dos muestras cortas no bastan para fijar la precisión. No se ajustaron los umbrales: hacen falta más caminatas (≥ 100 pasos, varias repeticiones) antes de cambiarlos o de decidir sobre `TYPE_STEP_COUNTER`.

## 7. Evaluación de `TYPE_STEP_COUNTER` (solo documental)

**No se escribió ni integró código nativo** (la hoja de ruta exige aprobación y pruebas). Lo siguiente se basa en documentación general de Android y **no se verificó en este entorno ni en un dispositivo**; comprobar contra la documentación oficial antes de decidir.

| Aspecto | Qué habría que confirmar |
|---|---|
| Disponibilidad | No todos los dispositivos lo tienen; detectar con el gestor de sensores |
| Permiso | Probablemente `ACTIVITY_RECOGNITION` en tiempo de ejecución desde Android 10; cambio en `AndroidManifest.xml` (C si se aprueba, E coordina) |
| Semántica | Valor acumulado desde el último reinicio del teléfono; hay que guardar una línea base y detectar reinicios |
| Día local | Asignar cada diferencia al día del instante de la lectura (mismo principio que el acelerómetro) |
| Segundo plano | Comprobar si sigue contando con la app cerrada y con ahorro de batería; ahora el conteo por acelerómetro solo funciona con la app activa |
| Dependencia | Requiere plugin o canal nativo: `pubspec.yaml` es de E y no se cambia sin justificación |
| Comparación | Sin datos físicos propios no hay comparación con el acelerómetro estimado (D-07) |

## 8. Contratos y cambios solicitados a otros dueños

1. **E — `docs/CONTRACT.md`**: el párrafo de `StepProvider` ("persiste con upsert cada 20 pasos y al detener") quedó desactualizado: ahora se guardan incrementos con `addSteps`, cada 20 pasos o 30 s, al detener y al recargar; `addManualSteps` devuelve `bool`.
2. **E — `app.dart`/ciclo de vida** (opcional): llamar `StepProvider.flush()` al pasar la app a segundo plano reduce la ventana en que un cierre forzado puede perder los últimos pasos. No se tocó `app.dart`.
3. **E — Hoy** (opcional): `dashboard_screen.dart` evita `steps.load()` si `isTracking`; con el cambio ya no es necesario (recargar guarda lo pendiente), pero no estorba.
4. **A — esquema, solo propuesta (no implementada)**: para distinguir manual de automático por registro haría falta guardar el origen (p. ej. una columna de pasos manuales separada de la de sensor, o filas por origen). Requiere migración v1→v2 (dueño: A); presentar y acordar antes de implementar.
5. **B/E — D-13 (retos por días únicos)**: solo tras integrar B y C y aprobar la semántica. No se tocó.

## 9. Bloqueos, limitaciones y pendientes

- M09 parcial: faltan detener/reiniciar, medianoche y segundo plano en teléfono real, y caminatas más largas.
- El detector de picos sobrecuenta (+9 en 51 pasos en la mano; +6 en 49 en el bolsillo) y suma 1 paso por golpe fuerte.
- El conteo solo funciona con la aplicación activa; si el sistema la detiene, el conteo se interrumpe. Con cierre forzado se pueden perder los pasos aún sin guardar (hasta 19, o los de los últimos 30 s si no llega otro paso).
- Si `addSteps` falla de forma persistente, los pasos se conservan solo en memoria hasta que se pueda guardar.
- Cambios manuales de la hora hacia atrás no tienen un tratamiento especial: los pasos se asignan al día que marque el reloj en ese momento. Cambios de horario de verano no se probaron.
- La precisión del detector de picos no cambió; solo se midió con dos caminatas cortas (6 bis).
- Pendiente: elegir y probar la alternativa nativa, origen por registro, D-13, evidencia M09.

## 10. Cómo reproducir y entender el cambio

Flujo: `StepCounterScreen` → `StepProvider` → `StepRepository.addSteps` → SQLite `step_records`.

1. El acelerómetro emite una muestra; `_onEvent` detecta el pico.
2. `_registerStep` suma 1 a `_unsaved[día del instante]` y avisa a la pantalla.
3. Cada 20 pasos, a los 30 s, al detener o al recargar, `_persist` guarda cada incremento con `addSteps` y lo resta de lo pendiente.
4. `todaySteps` = guardado de hoy + pendiente de hoy; `stepsInRange` suma ambos en `[from, to)`.
5. Solo hay un guardado del sensor a la vez; los registros manuales escriben su propia suma. Como cada escritura suma (no reemplaza), el total no depende del orden.

Para reproducir D-11 en pruebas: `test/steps_reliability_provider_test.dart` usa un reloj falso, un acelerómetro falso y un repositorio que puede fallar o quedarse esperando.
