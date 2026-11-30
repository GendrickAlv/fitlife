# FitLife · Informe E05 — Integración continua

- **Rama:** `ci/fitlife-quality` (sobre `fix/onboarding-hardening` `5ac8f2d`)
- **Workflow:** `.github/workflows/ci.yml`
- **Fecha:** 30 de noviembre de 2026

---

## 1. Configuración implementada

- **Disparadores:** `pull_request` y `push` hacia `main` (sin `pull_request_target`, sin secretos y sin auto-merge ni despliegue).
- **Permisos y concurrencia:** `permissions: contents: read`; `concurrency` agrupada por workflow y ref con `cancel-in-progress: true`; límite `timeout-minutes: 15` en `ubuntu-latest`.
- **SDK reproducible:** `subosito/flutter-action@v2` fijado a **Flutter `3.50.1` (`channel: stable`)** / Dart `3.14.0`, acorde al entorno local del equipo y `pubspec.yaml` (`sdk: ^3.14.0`).
- **Pasos de calidad:**
  1. Verificación de `libsqlite3.so` (`libsqlite3-dev` solo si falta) para compatibilidad con `sqflite_common_ffi` en Linux.
  2. `flutter pub get --enforce-lockfile` (sin actualizar paquetes).
  3. Verificación `dart format --output=none --set-exit-if-changed` únicamente sobre los archivos `.dart` modificados en el PR (evita bloquear por formato histórico).
  4. `flutter analyze --no-pub`.
  5. `flutter test --no-pub --reporter expanded`.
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

- **Validación local:** Estructura YAML comprobada y comandos equivalentes (`flutter analyze --no-pub`: 0 incidencias; `flutter test --no-pub`: 118/118 pruebas aprobadas) verificados sobre el árbol actual.
- **Ejecución remota en GitHub Actions:** **Pendiente** hasta que se autorice publicar la rama `ci/fitlife-quality` y abrir/ejecutar un PR en GitHub.
