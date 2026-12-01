# FitLife · Informe E04-R1

30 de noviembre de 2026 · Rama `ci/fitlife-quality` · Base `2cc3c93`

## Ajustes, recuperación y concurrencia

| Hallazgo | Corrección y reproducción |
|---|---|
| Ajustes sobrescribía el perfil tras una salida parcial | Abrir **Completar perfil y bienvenida**, cambiar el nombre, rechazar la escritura de preferencias de E y volver con **Atrás**. Ajustes vuelve a tomar los valores del perfil vigente en cualquier salida de la ruta. **Guardar** conserva el nombre nuevo. La prueba vuelve a leer el almacenamiento tras guardar. La confirmación para descartar un borrador de Ajustes sigue activa. |
| Un perfil escrito a medias convertía una instalación nueva en histórica | Antes de escribir el perfil por primera vez, el flujo confirma un registro `pending`. Si falla el cierre, la reapertura usa ese registro y ofrece la bienvenida aunque existan claves de perfil. La prueba guarda el perfil, rechaza el cierre y vuelve a abrir el servicio. |
| Un reintento aceptaba valores que solo estaban en caché | La carga y las comprobaciones tras escritura recargan `SharedPreferences` desde la plataforma. El caso de regresión rechaza el marcador de un usuario previo, pulsa **Recargar** con el rechazo activo y comprueba que continúa el aviso. Al levantar el rechazo, **Recargar** permite llegar a Hoy. |
| Las preferencias visuales se escribían por separado | Estado, silueta y objetivos se guardan juntos en el registro versionado `e04_onboarding_snapshot`. Una escritura rechazada conserva el registro anterior. El servicio lee las claves E03 cuando falta el registro nuevo y las conserva intactas. Las pruebas comprueban los estados `completed`, `skipped` y `legacy` y la reapertura tras un fallo. |
| El tema y el cierre podían escribir el perfil simultáneamente | Durante cada escritura, la pantalla bloquea la otra acción y la salida. El reintento del tema conserva su error por separado. El tema parte del perfil leído en almacenamiento, así un cambio de apariencia posterior a un fallo no arrastra el borrador rechazado. Las pruebas retardan ambos guardados. Otra prueba comprueba que la cola del servicio atiende la segunda escritura después de que falle la primera. |
| Faltaba comprobar el contraste del paso 2 | La prueba verifica que está en el paso 2 y aplica la pauta de contraste de Flutter en claro y oscuro, a 360 dp con texto al 130 %. |

Solo cambia el formato de las preferencias de E. La lectura de E03 es compatible y la adopción del registro nuevo ocurre al guardar. El perfil y las preferencias de E siguen en escrituras separadas. Si ya se guardó el perfil cuando falla E, volver a Ajustes muestra ese perfil. En una instalación nueva el marcador pendiente permite retomar el flujo.

## Contrato pendiente con el frente B

`OnboardingFlow._saveProfile()` es el punto de integración. Hoy, cuando E solicita un guardado, exige que el provider no informe error y compara el perfil completo con lo leído después de recargar `SharedPreferences`. Si falla la lectura o difieren los valores, mantiene el flujo abierto y muestra un error. Esta verificación confirma los valores observados. Un setter que devuelve `false` al guardar un valor que ya coincidía sigue siendo indistinguible sin el contrato de B.

B debe propagar todos los `false` y excepciones de `ProfileRepository.save()`, incluido `remove()` cuando se borra el peso objetivo. `ProfileProvider.update()` debe exponer un resultado de la operación y reconciliar el perfil en memoria con una lectura de plataforma después de un fallo parcial. Si la propia lectura falla, debe conservar el último perfil confirmado y comunicar el fallo. El contrato debe impedir que otra operación o un error compartido oculte el resultado de la escritura que espera el llamador.

Pruebas que corresponden a B: `false` de un setter y de `remove()`, excepción tras guardar una parte, fallo en la lectura de recuperación, éxito confirmado y reintento tras el fallo. Comparar el resultado devuelto, el estado en memoria y un perfil leído después de recargar. E04-R1 conserva intactos el repositorio, el provider y el modelo de B. Hasta que B entregue el contrato, el guardado directo de Ajustes y la reconciliación general del provider mantienen esa limitación.

## GitHub Actions

El workflow conserva Flutter 3.50.1, permisos `contents: read` y `persist-credentials: false`. El paso de formato transmite rutas delimitadas por NUL y ejecuta Bash con `pipefail`. Un nombre contenido en el PR se pasa como argumento a Dart. Se comprobó en un repositorio temporal un Dart modificado, una eliminación, renombrados entre Dart y otras extensiones en ambos sentidos, un renombrado entre dos Dart y rutas con espacios, tildes, apóstrofo, corchetes, ampersand y guion inicial. También se comprobó un diff vacío y una referencia base inválida.

Las versiones fijadas de `sqflite_common_ffi` y `sqlite3` incorporan SQLite mediante hooks. Se retiró el paso de instalación de `libsqlite3-dev`. [Documentación de sqflite_common_ffi](https://pub.dev/packages/sqflite_common_ffi/versions/2.4.7#sqlite-library)

## Verificación local

Desde la raíz del repositorio. La suite usa perfiles ficticios y bases de pruebas en memoria.

```powershell
flutter analyze
flutter test
flutter build apk --debug
```

- Windows con Flutter 3.50.1 y Dart 3.14.0. `flutter analyze` terminó con **0 incidencias** y `flutter test` con **126/126 pruebas aprobadas en 17 archivos**. La suite conserva el aviso de un toque fuera de pantalla en `stats_screen_test.dart:192`.
- `flutter build apk --debug` generó `build/app/outputs/flutter-apk/app-debug.apk`. La comprobación de Android fue de compilación.
- El YAML se analizó localmente, los scripts pasaron `bash -n` y el paso de formato pasó los casos descritos arriba con Git Bash. Los permisos, los disparadores, la versión de Flutter y la configuración de checkout también se comprobaron en el YAML.
- Los ocho Dart del diff respecto de `origin/main` cumplieron el formato y `flutter pub get --enforce-lockfile --offline` pasó con la caché existente.

La validación física en Xiaomi Redmi Note 9 (Android 11) corresponde a E03, commit `ac36496`. Las pruebas físicas de E04-R1 y la ejecución de CI en `ubuntu-latest` quedan pendientes. [Bitácora física](../qa/FITLIFE_E01_BITACORA_REDMI.md#5-validación-física-e03-en-xiaomi-redmi-note-9-commit-ac36496)
