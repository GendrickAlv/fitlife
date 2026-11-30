# FitLife · Especificación de Arranque y Onboarding (E03)

## 1. Arranque nativo y Gate inicial
- **Splash nativo Android:**
  - `android/app/src/main/res/drawable/launch_background.xml` y `drawable-v21/launch_background.xml` usan `@color/fitlife_launcher_background` (`#205344`) con el recurso oficial `@drawable/fitlife_launcher_foreground` centrado.
  - `values-v31/styles.xml` configura `windowSplashScreenBackground` y `windowSplashScreenAnimatedIcon` para Android 12+.
  - `NormalTheme` usa `@color/fitlife_normal_background` (`#F6F8F4` claro / `#121212` oscuro) para evitar flash blanco en modo oscuro.
- **`OnboardingGate` (`lib/screens/onboarding/onboarding_gate.dart`):**
  - Se monta como `home` en `FitLifeApp` sin desmontar `MultiProvider` al cambiar `ThemeMode`.
  - Todos los providers raíz se crean con `lazy: false` para iniciar su carga en paralelo desde el primer frame.
  - Muestra `_LaunchSplashView` sin `Future.delayed` artificial mientras `OnboardingService` resuelve `SharedPreferences`.
  - Si falla la carga inicial, muestra `LoadNotice` con **Reintentar** y **Continuar sin configurar** sin marcar el onboarding como completado.

## 2. Detección de usuario previo y persistencia
- **Servicio exclusivo de E:** `OnboardingService` (`lib/services/onboarding_service.dart`) usa claves con namespace en `SharedPreferences`:
  - `e03_onboarding_version` (`1`)
  - `e03_onboarding_status` (`completed`, `skipped`, `legacy`)
  - `e03_silhouette_style` (`neutral`, `feminine`, `masculine`)
  - `e03_focus_goals` (`List<String>`)
- **Protección de usuarios existentes:** si no existe `e03_onboarding_version`, el servicio comprueba claves `profile_*` existentes y registros en `ActivityProvider`, `HydrationProvider` y `WeightProvider`. Si hay datos previos, marca `legacy` y dirige directamente a `HomeShell` sin sobrescribir preferencias ni mostrar bienvenida.

## 3. Flujo de bienvenida y 3 pasos (`OnboardingFlow`)
- **01 · Bienvenida:** cabecera de marca con formas geométricas planas (`OnboardingScaffold`), título «Bienvenido a FitLife», subtítulo funcional, botón **Comenzar** y acción **Configurar después** (guarda `skipped`).
- **02 · Paso 1 de 3 — Sobre ti:** campos opcionales **Nombre** y **Altura (cm)** vacíos por defecto (nunca prellena `Atleta` ni `170`). Orienta a `Registro › Peso` para el peso inicial mientras se acuerda el contrato con el frente B.
- **03 · Paso 2 de 3 — Tus objetivos:** selección múltiple opcional de enfoque (`OnboardingGoal`) y **Sesiones por semana (opcional)** (`Aún no lo sé` o `1–7` mapeado a `weeklyWorkoutGoal` solo si se elige un número).
- **04 · Paso 3 de 3 — A tu manera:** selector de silueta (`Neutral`, `Femenina`, `Masculina`) conectado a `BodySilhouette` en `Hoy` y `Perfil y ajustes`, y selector de apariencia (`Sistema`, `Claro`, `Oscuro`) reutilizando `ProfileProvider`.
- El botón `Atrás` (y `PopScope`) navega entre pasos conservando el borrador, incluso al cambiar el tema a mitad del flujo.
