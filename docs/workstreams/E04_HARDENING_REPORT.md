# FitLife · Informe E04 — Robustez de arranque, guardado seguro y accesibilidad

Este informe registra la entrega inicial `5ac8f2d`. La recuperación, las pruebas y el contrato de persistencia vigentes se detallan en el [informe E04-R1](E04_R1_REPORT.md).

- **Rama:** `fix/onboarding-hardening` (creada desde `origin/main` en `fcf9c23`)
- **Fecha:** 30 de noviembre de 2026

---

## 1. E04a — Robustez del arranque (`OnboardingGate` y `OnboardingService`)

| ID | Caso reproducido | Causa raíz confirmada | Corrección implementada |
|---|---|---|---|
| **E04a-01** | Usuario previo sin claves `profile_*` ni `e03_*` y con carga retrasada de SQLite | `OnboardingService.load()` resolvía `pending` en ~1 ms mientras `ActivityProvider` / `HydrationProvider` / `WeightProvider` seguían con `isLoading == true`, mostrando `OnboardingFlow` antes de comprobar SQLite. | `OnboardingService` marca `awaitingRecords = true` (`initialized = false`) cuando no hay marcadores en `SharedPreferences` ni `recordsLoaded = true`, manteniendo `_LaunchSplashView` hasta resolver. |
| **E04a-02** | Error en proveedores de registros con listas vacías | `OnboardingGate` solo comprobaba `!isLoading`, deduciendo primera instalación ante un fallo de lectura SQLite. | `OnboardingGate` verifica `hasRecordErrors`; si hay error sin registros confirmados, `OnboardingService.resolveRecords` establece `_error` y muestra `LoadNotice` con **Reintentar** y **Continuar sin configurar** (sin marcar completado). |
| **E04a-03** | Salida anticipada si existe al menos un registro confirmado | Se esperaba a que terminaran las tres consultas incluso tras confirmar un registro. | En cuanto cualquiera de los tres providers tiene registros (`hasExistingRecords`), `resolveRecords` resuelve inmediatamente a `OnboardingStatus.legacy` y va a `HomeShell`. |

**Pruebas:** `carga retrasada con registro previo no muestra bienvenida` y `error al consultar registros previos no deduce primera instalación` en `test/onboarding_test.dart`.

---

## 2. E04b — Ajustes y guardado seguro (`SettingsScreen` y `OnboardingService`)

| ID | Caso reproducido | Causa raíz confirmada | Corrección implementada |
|---|---|---|---|
| **E04b-01** | Escrituras no verificadas en `SharedPreferences` y concurrencia | `OnboardingService` no comprobaba el `bool` devuelto por `setInt`/`setString`/`setStringList` y permitía llamadas concurrentes. | Se añadió el adaptador `OnboardingStore` (`SharedPreferencesOnboardingStore` por defecto), cola secuencial `_serialized`, verificación individual de cada `bool` y escritura de `e03_onboarding_version`/`e03_onboarding_status` al final. `SharedPreferences` no ofrece transacciones ACID multi-clave; escribir el estado al final evita marcar completado tras un fallo parcial. |
| **E04b-02** | Controladores desactualizados al volver de `OnboardingFlow(isEditing: true)` a `SettingsScreen` | Los controladores de `SettingsScreen` solo se inicializaban en `initState()` y al volver no se sincronizaban, provocando que un posterior `Guardar` revirtiera nombre, altura o sesiones. | `OnboardingFlow` devuelve `true` al guardar y `false` al cancelar; `SettingsScreen._openPreferencesFlow` sincroniza los controladores con `ProfileProvider.profile` al regresar tras guardado confirmado. |
| **E04b-03** | Cambios locales pendientes en `SettingsScreen` al abrir la configuración asistida | Abrir `OnboardingFlow` sin avisar podía confundir o descartar silenciosamente un borrador local. | `_hasUnsavedEdits` detecta modificaciones locales y muestra un diálogo de confirmación (`Seguir editando` / `Descartar y abrir`). Cancelar `OnboardingFlow` con **Atrás** no altera nombre/altura/sesiones; el selector de **Tema** sigue aplicando la apariencia en vivo de forma coherente con Ajustes. |

**Pruebas:** `OnboardingService detecta fallo parcial o retorno false y permite reintentar` en `test/onboarding_test.dart` y 2 pruebas de integración en `test/settings_sync_test.dart`.

---

## 3. E04c — Accesibilidad, contraste y revisión de módulos paralelos

- **Ajuste de contraste en cabecera de onboarding:** En `lib/screens/onboarding/onboarding_header.dart`, `shapeSecondary` se oscureció a `#2B6754` (claro) y `#284035` (oscuro) para reforzar el contraste del indicador textual blanco (`1 de 3`..`3 de 3`) sobre las formas geométricas del encabezado.
- **Pares de contraste medidos sobre colores reales implementados (sRGB opacos):**
  - Texto blanco (`#FFFFFF`) sobre cabecera `#205344`: **8,82:1**; sobre `#2B6754`: **6,62:1**.
  - Oscuro neutro `#F2F4F1` sobre fondo `#121212`: **16,94:1**. Sobre superficie `#1E1E1E`: **15,07:1**.
  - Texto secundario oscuro `#A7AFA8` sobre `#242424`: **6,90:1**.
  - Texto sobre primario oscuro `#15241B` sobre `#8FBEA2`: **7,73:1**.
- **Verificación automatizada:** `onboarding cumple pautas de contraste, etiquetas y tacto en claro y oscuro` (`360 dp`, escala `130%`, claro y oscuro) y `onboarding a 320 dp, escala 200% y modo oscuro sin desbordes` en `test/onboarding_test.dart`.
- **Observaciones en modo lectura para otros frentes (sin modificar sus archivos):**
  - **Frente B / C (`StepCounterScreen`):** `lib/screens/sensors/step_counter_screen.dart:53` usa `profile.profile.heightCm` (`170 cm` por defecto) para calcular la zancada sin distinguir si fue confirmada, y la línea `171` usa un `ExpansionTile` sin `PageStorageKey` propio (seguro mientras su `ListView` no tenga `PageStorageKey`).
  - **Frente D (`exercise_detail_screen.dart`, `routines_screen.dart`):** `exercise_detail_screen.dart:408-411` define colores literales en `_SwatchPainter` fuera de `AppColors`; `routines_screen.dart:99-119` envuelve el botón de nueva rutina en una `Card` tintada y usa `CircularProgressIndicator()` directo en lugar de `LoadingNotice`.
  - **Frente B (`settings_screen.dart`):** Los 6 campos del formulario conservan `prefixIcon` y `name_field` sobrescribe `border: OutlineInputBorder()`.
- **Contratos pendientes (sin implementación unilateral):**
  - **B:** distinguir altura desconocida vs confirmada en `UserProfile` / IMC; API de peso inicial con `WeightProvider`.
  - **A/B:** separar disponibilidad semanal (días) de meta de sesiones `weeklyWorkoutGoal`.
  - **C:** metas de pasos y cálculo de zancada con altura confirmada.
- **Pendientes en dispositivo físico (Redmi Note 9):** TalkBack real, escalado físico de texto, cambio real de día, prueba de primera instalación limpia en entorno separado (no en el teléfono con datos) y protocolo de usabilidad con voluntarios adultos.

---

## 4. Verificación automatizada y compilación (E04)
- `dart format` sobre los 7 archivos Dart editados: **PASS**.
- `flutter analyze --no-pub`: **0 incidencias**.
- `flutter test --no-pub`: **118/118 pruebas aprobadas** (incluidas 4 pruebas nuevas en `test/onboarding_test.dart` y 2 en `test/settings_sync_test.dart`).
- `flutter build apk --debug --no-pub`: **PASS** (`build/app/outputs/flutter-apk/app-debug.apk`, sin instalar en el Redmi).
