# FitLife · Fase 01 de estabilización

**Lista para revisión** · 28 de noviembre de 2026

## Base y entorno

- Rama local `chore/phase-01-stabilization` sobre `52c7d50adc7fe5fc8fe9a826f39fb4e14a54806c`. El commit coincide con la instantánea y con las referencias locales `main` y `origin/main`. Los cambios de fase están en un directorio Git vinculado y todavía quedan por confirmar en un commit.
- La copia original tenía tres archivos generados de Windows marcados como modificados. El directorio de fase se creó limpio y los archivos locales quedaron en la copia original.
- La base contiene 72 archivos Dart en `lib/`, 14 archivos de prueba, siete providers y seis tablas SQLite. La ejecución inicial registró 63 pruebas. El README y la documentación técnica declaraban 54 en 13 archivos, y el guion declaraba 53 en 13. El README ahora remite a este reporte para resultados medidos.
- Windows 11 25H2, Flutter 3.50.1 estable y Dart 3.14.0. Android SDK y sus licencias estaban disponibles. Visual Studio carece de los componentes de escritorio C++ necesarios para Windows. Chrome y Edge fueron detectados. La ejecución de FitLife en Web y Windows quedó fuera de las pruebas de esta fase.
- Dart cumple la restricción de `pubspec.yaml` y Flutter cumple el mínimo del lock. La dependencia fijada fue `material_ui` 1.11.1, publicada por Flutter. Se mantuvo el contrato de imports. [Versión fijada en pub.dev](https://pub.dev/packages/material_ui/versions/1.11.1).
- El primer `flutter pub get` resolvió el grafo y salió con código 1 al crear enlaces simbólicos de plugins de Windows. La repetición usó `$env:FLUTTER_WINDOWS = 'false'` en el proceso de PowerShell para verificar Android. `pubspec.lock` quedó igual. Durante la primera compilación Gradle descargó e instaló automáticamente Android SDK Platform 35, revisión 2.

## Resultados reproducibles

Los comandos de análisis, pruebas y compilación se ejecutaron con `--no-pub` después de resolver las dependencias. Las pruebas usaron `--reporter expanded`.

| Comando | Base | Resultado final | Estado |
|---|---|---|---|
| `git status --short` y `git rev-parse HEAD` | Código 0. Directorio de fase limpio en `52c7d50` | Código 0. Cambios acotados en el mismo HEAD base | PASS |
| `flutter --version` y `dart --version` | Código 0. Flutter 3.50.1 y Dart 3.14.0 | Código 0. Mismas versiones | PASS |
| `flutter doctor -v` | Código 0. Android listo y advertencia de Windows | Código 0. Android listo con el flag de proceso | PASS para Android |
| `flutter devices` | Código 0. Windows, Chrome y Edge | Código 0. Android 16 (API 36) en `emulator-5570`, Chrome y Edge durante la prueba | PASS |
| `flutter pub get` | Código 1 por enlaces de Windows. Código 0 al repetir con el flag de proceso | Código 0 con el flag. Lock idéntico | PASS |
| `flutter analyze --no-pub` | Código 0. Sin incidencias | Código 0. Sin incidencias en la repetición final | PASS |
| `flutter test --no-pub` | Código 0. 63 pruebas pasaron | Código 0. 68 pruebas pasaron en 14 archivos | PASS |
| Pruebas focalizadas de validación, hidratación, ajustes y repositorios | Código 1 con las regresiones añadidas y el código original. 24 pruebas pasaron y 4 reprodujeron defectos | Código 0. 29 pruebas pasaron | PASS |
| `flutter build apk --debug --no-pub` | Código 0. APK generado | Código 0. `build/app/outputs/flutter-apk/app-debug.apk` | PASS |
| Arranque en Android | Instalación por ADB. La espera inicial expiró y luego se observó Inicio | Código 0. `flutter run -d emulator-5570 --no-pub --no-resident --use-application-binary=build/app/outputs/flutter-apk/app-debug.apk` | PASS |
| `dart format` en los nueve Dart editados | No aplica | Código 0 | PASS |
| `git diff --check` y `git diff --stat` | Directorio de fase limpio | Código 0. Diez archivos versionados con cambios y dos documentos nuevos | PASS |
| Casos Android M01–M11 | Pendientes en la base | Resultados por caso en la matriz | Verificación parcial |

El APK debug comprobado tiene SHA-256 `E6929D162C6FD7DF1B7CCD491E0FF5FDDBE27A044208BAFEDE7F8FEA8393E69C`.

## Hallazgos y correcciones

| Prioridad | Evidencia y reproducción | Resolución |
|---|---|---|
| P1 | `AppDatabase.database` guardaba en `_opening` el mismo Future fallido. En una prueba FFI, una ruta bloqueada falló incluso en el siguiente acceso, después de configurar una ruta válida. | `lib/data/database/app_database.dart` comparte la apertura concurrente y libera el estado al resolverla. `close()` espera una apertura en curso. La prueba reproduce el error y comprueba el reintento y la lectura de las cuatro rutinas semilla. |
| P1 | `Validators.parseNumber` devolvía NaN y las comparaciones de positividad y rango lo dejaban pasar. | `lib/core/utils/validators.dart` devuelve `null` si el valor es inválido o no finito. Conserva coma, punto y espacios exteriores. Las pruebas cubren NaN, infinitos, desbordamiento, ausencia de texto y límites. |
| P1 | `WaterFormSheet._save` redondeaba `250,5` dentro del rango permitido. | `lib/screens/hydration/water_form_sheet.dart` valida cantidades enteras entre 50 y 5000 ml antes de convertirlas a `int`. La prueba de widget comprueba que la fracción no escribe y que dos intentos consecutivos con `250,0` guardan una sola fila de 250 ml. |
| P1 | `SettingsScreen._save` validaba `2000,0` como entero, pero `int.parse` producía `FormatException` al guardarlo. | `lib/screens/settings/settings_screen.dart` comparte la validación de enteros y usa el mismo análisis numérico al guardar sus tres metas. La regresión cubre coma y punto. |
| P2 | En los providers de rutinas, actividades, peso, agua y retos, `_run` agrupa la escritura y `getAll` en un solo `catch`. Si escribe y falla la recarga, la interfaz puede mostrar «Error al guardar» aunque el registro exista. | Hallazgo por lectura del flujo. Queda pendiente aislar un fallo de lectura después de una escritura y revisar el reintento de la UI. |
| P2 | `StepProvider._rollDayIfNeeded` puede recibir dos operaciones alrededor de medianoche mientras espera el guardado del día anterior. `stop()` cancela el stream, pero esa cancelación no espera el trabajo asíncrono iniciado por un callback. `dispose()` cancela el temporizador y la suscripción. | Hallazgo por lectura del flujo. Queda pendiente reproducir los intercalados con un reloj y E/S controlados. |

La regla de rutinas e historial en `lib/screens/routines/form_helpers.dart` delega en `Validators.intInRange`. Series, repeticiones, minutos, calorías y descansos ya validaban enteros. Pasos manuales valida y convierte con `int`. Los retos exigen enteros salvo la meta de agua en litros. Peso, carga, estatura y litros siguen admitiendo decimales. Se conservan los rangos, el esquema SQLite v1 y las preferencias existentes.

Las pruebas de repositorio cubren CRUD de rutinas, actividades, peso, agua y retos, rangos de actividad y agua `[inicio, fin)`, retos por semana y la clave foránea `ON DELETE SET NULL` que conserva la actividad al borrar su rutina. Las pruebas de widgets cubren estados vacíos, validación y navegación. Las correcciones se centraron en los puntos de fallo reproducidos, con las mismas dependencias y arquitectura.

## Android · Matriz de prueba

Pruebas del 28 de noviembre de 2026 sobre el HEAD base más el diff de fase. Emulador aislado Pixel 10 Pro x86-64 con Android 16 (API 36), pantalla equivalente a 360 × 800 dp y zona `America/Santo_Domingo`. Las muestras fueron ficticias. El emulador se cerró a petición del usuario. Se confirmó la eliminación de la rutina, las actividades y el reto de prueba. Quedó pendiente confirmar la limpieza de las muestras de peso, agua y perfil en ese entorno.

| ID | Estado y evidencia |
|---|---|
| M01 | **PASS.** Inicio, cinco pestañas y apertura y retorno de Peso, Hidratación, Desafíos, Sensor, Ajustes y Acerca de. |
| M02 | **PASS.** Creación con ejercicio, consulta, favorito, edición y eliminación de la rutina. La actividad asociada seguía en Historial al borrar la rutina. |
| M03 | **PASS.** Creación manual y desde la rutina, edición, borrado y Deshacer. El historial quedó vacío al retirar ambas muestras. |
| M04 | **PENDIENTE.** Se confirmó el registro de 72,5 kg, el gráfico y la edición a 73,5 kg. Falta confirmar el borrado en Android. El CRUD del repositorio pasó. |
| M05 | **PENDIENTE.** Se comprobó el acceso rápido, el formulario personalizado, el gráfico y la edición a 300 ml. El total con los dos registros fue 550 ml. Falta confirmar el borrado en Android. El CRUD del repositorio pasó. |
| M06 | **PASS.** El reto avanzó de 0/3 a 2/3 con dos actividades. Al editar la meta mostró 2/4. El borrado dejó el estado vacío. |
| M07 | **PASS.** Tras `am force-stop` y un arranque en un proceso nuevo, se comprobaron rutina, actividades, peso, hidratación, reto y perfil. |
| M08 | **PASS.** Perfil y meta `2500,0` guardados. Al reabrir estaban cargados el perfil de prueba y el tema Oscuro seleccionado. |
| M09 | **PENDIENTE.** Falta la caminata con un Android físico. La suite verificó el modo manual y el comportamiento con muestras de prueba. |
| M10 | **PENDIENTE.** Android rechazó vacío, NaN, valores fuera de rango y fracciones de agua. Guardó `250,0` y aceptó coma y punto en peso. La prueba de widget verificó dos intentos consecutivos sin duplicación. Falta confirmar la cancelación en Android. |
| M11 | **PENDIENTE.** Se usaron navegación y teclado a 360 × 800 dp. Faltan escalado de texto y TalkBack. |

Para repetir las pruebas, ejecutar `flutter pub get`, `flutter devices` y `flutter run -d ID_ANDROID` desde la raíz con un perfil de prueba. Registrar dispositivo, versión, revisión y resultado de cada caso pendiente. Para persistencia, cerrar el proceso y volver a abrir la app desde el dispositivo. Retirar las muestras desde la interfaz al completar las verificaciones.

## Sensor y defensa técnica

El detector usa magnitud del acelerómetro de 11,5 m/s², rearme por debajo de 10,5 m/s² e intervalo mínimo de 300 ms. Guarda cada 20 pasos y al detener. El watchdog espera cuatro segundos por una muestra utilizable y hay modo manual. Se comprobó en pruebas el detector, timeout, errores del stream, parada y registro manual con datos sintéticos. La precisión y el comportamiento frente a reinicio, segundo plano o cambios de día quedan pendientes. En la fase 06 se puede comparar una caminata conocida con el acelerómetro y con un contador nativo, y comprobar ausencia de sensor, cierre y rollover con E/S controlada.

Cuando se guarda agua, el formulario valida el texto y entrega 250 ml al `HydrationProvider` si recibe `250,0`. El provider llama a `WaterRepository`, que escribe la fila entera en SQLite. Después se recarga la lista y se notifican los widgets para actualizar el total y el gráfico. Si el usuario escribe `250,5`, la validación detiene la operación antes de la escritura. Si SQLite falla al abrir, la siguiente operación puede reintentar la apertura.

## Puerta de salida

- [x] Base y herramientas verificadas con las dependencias existentes.
- [x] APK debug generado y arranque Android comprobado.
- [x] Análisis estático, pruebas automatizadas y validación de formularios comprobados.
- [ ] CRUD manual de peso y agua cerrado. Persistencia confirmada para todos los módulos.
- [ ] Sensor en dispositivo físico comprobado, o excepción aprobada por el equipo con verificación en la fase 06.
- [x] Diff revisado y documentación de la fase disponible.
- [ ] Aprobación del equipo para integrar en `main`.

La integración queda pendiente de las comprobaciones restantes y de la aprobación del equipo.
