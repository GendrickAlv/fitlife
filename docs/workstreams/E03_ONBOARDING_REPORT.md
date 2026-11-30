# FitLife · Informe de Trabajo E03 (Arranque, Onboarding y Personalización)

- **Rama:** `fix/ui-accessibility`
- **Commit base:** `3bcc42a`
- **Fecha:** 29 de noviembre de 2026

---

## 1. Investigación P0 (Conservación de datos tras instalar APK)
- **Causa raíz confirmada:** Al ejecutar `flutter install --debug -d 10.0.0.5:33285` en el lote anterior, Flutter CLI ejecutó `Uninstalling old version...` (`adb uninstall com.equipo4.fitlife`), eliminando `/data/user/0/com.equipo4.fitlife` (`fitlife.db` y `SharedPreferences`). Confirmado con `adb shell dumpsys package com.equipo4.fitlife` (`firstInstallTime=2026-11-29 23:09:35`).
- **Verificación de código:** `applicationId = "com.equipo4.fitlife"`, `fitlife.db` v1 y `ProfileRepository` no tienen llamadas destructivas.
- **Mitigación y pruebas:** `OnboardingService` detecta registros SQLite o claves `profile_*` previas sin escribir ni borrar datos (`test/onboarding_test.dart`). No se ha instalado ningún APK nuevo en el Redmi.

---

## 2. Tareas implementadas y archivos afectados
- **Splash nativo Android:** `android/app/src/main/res/values/branding.xml`, `values-night/branding.xml`, `values/styles.xml`, `values-night/styles.xml`, `values-v31/styles.xml`, `drawable/launch_background.xml`, `drawable-v21/launch_background.xml`.
- **Servicio y gate de arranque:** `lib/services/onboarding_service.dart`, `lib/screens/onboarding/onboarding_gate.dart`, `lib/app.dart` (`lazy: false` en providers raíz).
- **Flujo de bienvenida y personalización:** `lib/screens/onboarding/onboarding_header.dart`, `lib/screens/onboarding/onboarding_flow.dart`.
- **Silueta editable y Ajustes:** `lib/screens/dashboard/body_silhouette.dart`, `lib/screens/dashboard/dashboard_screen.dart`, `lib/screens/settings/settings_screen.dart`.
- **Pulido neutro de modo oscuro:** `lib/core/theme/app_theme.dart`, `docs/DESIGN_SYSTEM.md`.
- **Documentación y pruebas:** `docs/ux/ONBOARDING_SPEC.md`, `docs/qa/FITLIFE_E01_BITACORA_REDMI.md`, `test/onboarding_test.dart`.

---

## 3. Contratos pendientes de coordinación con otros integrantes
- **Frente B (Perfil y CRUD):**
  - Distinguir altura desconocida vs confirmada en `UserProfile` (evitar `170` asumido y bloquear cálculo de IMC cuando no haya altura confirmada).
  - Contrato para registrar peso inicial desde onboarding usando `WeightProvider`/`WeightRepository` (actualmente excluido del paso 1 y redirigido a `Registro › Peso`).
- **Frentes A / B (Entrenamientos y modelo):**
  - Separar disponibilidad semanal (días) de meta semanal de sesiones (`weeklyWorkoutGoal`).
- **Frentes C y D:** Sin modificaciones ni interferencias en sensores ni en biblioteca de ejercicios.

---

## 4. Verificación ejecutada
- `flutter analyze --no-pub`: **0 incidencias**.
- `flutter test --no-pub`: **112/112 pruebas aprobadas** (incluidas 4 nuevas pruebas de onboarding, omisión, detección de usuario previo con registros SQLite, cambio de tema sin perder borrador y diseño a `320 dp` al `200%`).
- `flutter build apk --debug --no-pub`: **PASS** (`build/app/outputs/flutter-apk/app-debug.apk`, sin instalar inicialmente; instalado después con `adb install -r`).

---

## 5. Validación física en Xiaomi Redmi Note 9 (`ac36496`)

Actualización no destructiva mediante `adb -s 10.0.0.5:33285 install -r` (`Success`, conservando `firstInstallTime=2026-11-29 23:09:35`). **15/15 comprobaciones manuales aprobadas:**

- Conservación de registros de peso, hidratación y actividades tras actualizar con `adb install -r`.
- Splash con logotipo oficial, sin pantalla blanca prolongada y transición fluida.
- Acceso al onboarding desde Perfil y ajustes.
- Formularios legibles y cómodos; selección de objetivos.
- Selección de las tres siluetas (`Neutral`, `Femenina`, `Masculina`) y aplicación correcta en `Hoy`.
- Persistencia de preferencias tras reiniciar la aplicación.
- Modo oscuro más neutro, identidad visual satisfactoria y ausencia de errores al cambiar de tema.

**Pendientes de verificación física:** lectura con **TalkBack**, escalado físico de texto del sistema, cambio real de día y primera instalación limpia en un entorno independiente.
