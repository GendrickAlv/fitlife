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
  - Si falla la carga inicial, muestra `LoadNotice` con **Recargar** y **Continuar sin configurar**. Esta última acción solo cambia la pantalla de la sesión actual.

## 2. Detección de usuario previo y persistencia
- `OnboardingService` guarda la versión de formato, el estado, la silueta y los objetivos juntos en `e04_onboarding_snapshot`. Recarga `SharedPreferences` desde la plataforma al abrir la app y verifica el valor tras cada escritura antes de actualizar lo que muestra el servicio.
- Si falta el registro de E04-R1, el servicio lee estas claves de E03. La primera escritura de E04-R1 conserva sus valores aplicables en el registro nuevo y deja las claves originales en el dispositivo.
  - `e03_onboarding_version` (`1`)
  - `e03_onboarding_status` (`completed`, `skipped`, `legacy`)
  - `e03_silhouette_style` (`neutral`, `feminine`, `masculine`)
  - `e03_focus_goals` (`List<String>`)
- Si falta un estado previo válido, el servicio busca claves de perfil y registros de actividad, agua o peso para reconocer a un usuario anterior.
- Antes de la primera escritura del perfil desde el flujo, E04-R1 confirma un registro con estado `pending`. Al reabrir, ese registro prevalece sobre las claves `profile_*` creadas durante el intento. Una edición desde Ajustes conserva el último estado visual confirmado hasta que finaliza el guardado.
- El guardado del perfil y el registro de preferencias de E usan escrituras distintas. Si el perfil se guarda y falla el registro de E, el flujo ofrece reintentar. Al volver a Ajustes, el formulario refleja el perfil vigente.

## 3. Flujo de bienvenida y 3 pasos (`OnboardingFlow`)
- **01 · Bienvenida:** cabecera de marca con formas geométricas planas (`OnboardingScaffold`), título «Bienvenido a FitLife», subtítulo funcional, botón **Comenzar** y acción **Configurar después** (guarda `skipped`).
- **02 · Paso 1 de 3 — Sobre ti:** campos opcionales **Nombre** y **Altura (cm)** vacíos por defecto (nunca prellena `Atleta` ni `170`). Orienta a `Registro › Peso` para el peso inicial mientras se acuerda el contrato con el frente B.
- **03 · Paso 2 de 3 — Tus objetivos:** selección múltiple opcional de enfoque (`OnboardingGoal`) y **Sesiones por semana (opcional)** (`Aún no lo sé` o `1–7` mapeado a `weeklyWorkoutGoal` solo si se elige un número).
- **04 · Paso 3 de 3 — A tu manera:** selector de silueta (`Neutral`, `Femenina`, `Masculina`) conectado a `BodySilhouette` en `Hoy` y `Perfil y ajustes`, y selector de apariencia (`Sistema`, `Claro`, `Oscuro`) reutilizando `ProfileProvider`.
- El botón `Atrás` (y `PopScope`) navega entre pasos conservando el borrador, incluso al cambiar el tema a mitad del flujo.
- Mientras se escribe el tema o se finaliza el flujo, la otra acción y la salida están deshabilitadas. Un cambio de tema parte del perfil leído en almacenamiento y su reintento se muestra por separado. El cierre requiere comprobar los valores solicitados del perfil cuando el flujo los escribe. El contrato de confirmación por operación sigue pendiente en el frente B. [Informe E04-R1](../workstreams/E04_R1_REPORT.md)
