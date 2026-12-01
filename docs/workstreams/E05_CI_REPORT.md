# FitLife · Informe E05 — Integración continua

- **Rama:** `ci/fitlife-quality` (sobre `fix/onboarding-hardening` `5ac8f2d`)
- **Workflow:** `.github/workflows/ci.yml`
- **Fecha:** 30 de noviembre de 2026

---

## 1. Configuración implementada

- **Disparadores:** `pull_request` y `push` hacia `main` (sin `pull_request_target`, sin secretos y sin auto-merge ni despliegue).
- **Permisos y concurrencia.** `permissions: contents: read` y `persist-credentials: false` en checkout. La concurrencia se agrupa por workflow y ref con `cancel-in-progress: true`. El límite es de 15 minutos en `ubuntu-latest`.
- **SDK reproducible:** `subosito/flutter-action@v2` fijado a **Flutter `3.50.1` (`channel: stable`)** / Dart `3.14.0`, acorde al entorno local del equipo y `pubspec.yaml` (`sdk: ^3.14.0`).
- **Pasos de calidad:**
  1. `flutter pub get --enforce-lockfile`. Las versiones fijadas, `sqflite_common_ffi` 2.4.7 y `sqlite3` 3.9.2, incluyen SQLite mediante hooks. El runner no necesita instalar `libsqlite3-dev`. [Documentación de sqflite_common_ffi](https://pub.dev/packages/sqflite_common_ffi/versions/2.4.7#sqlite-library)
  2. `dart format --output=none --set-exit-if-changed` sobre los Dart vigentes que cambió el PR. Git emite rutas delimitadas por NUL. Los renombrados se tratan como altas y bajas, así se formatea el destino Dart y se omiten las rutas que dejaron de existir.
  3. `flutter analyze --no-pub`.
  4. `flutter test --no-pub --reporter expanded`.
- **Compilación Android (`flutter build apk --debug --no-pub`):** Se mantiene obligatoria de forma local antes de integrar (verificada en E04) y fuera de este primer workflow mínimo para evitar consumo elevado de minutos de GitHub Actions con Gradle en cada push.

---

## 2. Cómo reproducir localmente y leer resultados

Desde la raíz del repositorio en PowerShell:
```powershell
$env:FLUTTER_WINDOWS = 'false'
flutter pub get --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
flutter build apk --debug --no-pub
```
- En GitHub Actions, cada PR mostrará el check **Analyze & Test (Flutter 3.50.1)**; si falla, el paso expandido indicará el archivo sin formato, el warning de `analyze` o el caso exacto de `flutter test`.

---

## 3. Validación local y pendientes

- **Validación local.** El registro de E04 inicial fue de 118 pruebas y 0 incidencias de análisis. El [informe E04-R1](E04_R1_REPORT.md) recoge los resultados actualizados, incluidos el análisis del YAML y la ejecución del paso Bash con rutas y renombrados de prueba.
- **Ejecución remota en GitHub Actions:** **Pendiente** hasta que se autorice publicar la rama `ci/fitlife-quality` y abrir/ejecutar un PR en GitHub.
