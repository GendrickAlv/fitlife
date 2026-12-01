# FitLife · Bitácora QA Redmi (Integrante E — E01)

- **Rama:** `fix/ui-accessibility`
- **Fecha:** 29 de noviembre de 2026
- **Estado:** Correcciones de Lote 1 y Lote 2 implementadas y verificadas en suite automatizada; **pendientes de validación física** en el teléfono Redmi.

---

## 1. Hallazgos, causas raíz y soluciones implementadas

### Lote 1 · UI, accesibilidad y consistencia
| Aspecto | Hallazgo | Causa raíz / Solución implementada | Archivos |
|---|---|---|---|
| Calendario semanal | Iniciales `L M M J V S D` y fondo con alfa `0.48` en días futuros | Actualizado a `L M W J V S D` manteniendo `Semantics.label` en español completo (`DateFormat.MMMMEEEEd('es')`). Días futuros usan superficie opaca `scheme.surface` con borde `scheme.outlineVariant`. | `lib/screens/dashboard/week_strip.dart`, `docs/DESIGN_RULES.md`, `docs/ux/HOME_INTERACTION_SPEC.md` |
| Selectores de Inicio | Altura desigual al envolver texto en escala intermedia | Se descartó `IntrinsicHeight` (incompatible con `LayoutBuilder` interno) y se calculó la altura mínima uniforme con `TextPainter` (`_expandedHeight`). A escala >125% (130%, 200%) o `<312 dp` se apila con botones uniformes de `56 dp`. | `lib/screens/dashboard/metric_selector.dart` |
| Márgenes de Inicio | Lateral de `12 dp` distinto al resto de la app | Unificado a `16 dp` en `DashboardScreen` y documentado en el sistema de diseño. | `lib/screens/dashboard/dashboard_screen.dart`, `docs/DESIGN_SYSTEM.md` |
| Encabezados de sección | Sangría duplicada (`32 dp`) en `SettingsScreen` | `SectionHeader` ahora usa `padding` por defecto `EdgeInsets.fromLTRB(0, 20, 0, 8)` configurable. | `lib/widgets/section_header.dart` |
| Carga y error compartidos | `LoadNotice` dependía solo del color; `CircularProgressIndicator` sin semántica | Añadido `Icons.error_outline` en `LoadNotice` y creado `LoadingNotice` con `Semantics(liveRegion: true)` aplicado en `Registro`, `Hidratación`, `Peso`, `Desafíos` y `Progreso`. | `lib/widgets/fit_life_layout.dart`, `history_screen.dart`, `hydration_screen.dart`, `weight_screen.dart`, `challenges_screen.dart`, `stats_screen.dart` |

### Lote 2 · Incidencias reportadas en pruebas físicas (Redmi)
| Incidencia en Redmi (versión previa a Lote 1) | Causa raíz confirmada | Solución implementada | Archivos |
|---|---|---|---|
| `Hoy` quedaba en fecha anterior (27 nov) y no mostraba agua/peso recién registrados hasta reiniciar | `DashboardScreen` vive en `IndexedStack` (`HomeShell`) y solo sincronizaba `_today` por `Timer` o `AppLifecycleState.resumed`. Al cambiar de día sin `resumed`, las consultas de `Hoy` seguían filtrando por el día previo. | `HomeShell` pasa `isActive: _index == 0` a `DashboardScreen`; se sincroniza `_today` en `didUpdateWidget` y en `build()` vía `addPostFrameCallback` si cambió el día local. | `lib/screens/shell/home_shell.dart`, `lib/screens/dashboard/dashboard_screen.dart` |
| Error `type 'double' is not a subtype of type 'bool' in type cast` en `Progreso > Actividad` (reproducido también al cambiar tema sistema oscuro → claro sin cerrar la app) | `ExpansionTile` dentro de `ChartValues` no tenía `PageStorageKey` propia, por lo que colisionaba en `PageStorage` con la `PageStorageKey('stats-activity')` (`double` de scroll del `ListView` vs `bool` de `ExpansionTile`). Se descartó fallo en `fl_chart 1.3.1` y en providers. | Asignada `key: PageStorageKey<String>('chart-values-$label')` al `ExpansionTile` de `ChartValues`. | `lib/widgets/chart_values.dart` |

---

## 2. Verificación automatizada

- `flutter analyze --no-pub`: **0 incidencias**.
- `flutter test --no-pub`: **108/108 pruebas aprobadas**, incluyendo nuevas pruebas de regresión en:
  - `test/dashboard_screen_test.dart`: iniciales `L M W J V S D` con semántica en español, altura uniforme de selectores a `100%`, `130%` y `200%`, y sincronización automática de `Hoy` al avanzar de día y registrar agua/peso.
  - `test/stats_screen_test.dart`: interacción completa en `Actividad` (gráficos, `ChartValues`, `30 días`/`7 días`, cambio de pestañas) y cambio dinámico de tema sistema oscuro → claro con `StatsScreen` montada.

---

## 3. Observaciones pendientes y próximas decisiones

- **Pantalla de arranque (*splash screen*):** Se observó una pantalla completamente blanca durante algunos arranques en el Redmi. Queda registrado como pendiente para la futura implementación del *splash screen*.
- **Onboarding y personalización inicial:** Siguiente trabajo planificado; se diseñará antes de implementarlo en código.
- **IMC, apariencia y calorías:** Conservar las observaciones previas del equipo para revisión de diseño y fases correspondientes (sin diagnóstico médico en IMC y manteniendo etiquetas de estimación en calorías).

---

## 4. Validación física posterior al commit `3bcc42a` y hallazgo P0

- **Calendario `L M W J V S D` y miércoles `W`:** Verificados físicamente en el Redmi Note 9.
- **Error `double`/`bool` en `Progreso > Actividad`:** No reapareció al alternar entre modo claro y oscuro.
- **Tema en `Perfil y ajustes`:** Selector Sistema / Claro / Oscuro confirmado como existente y funcional.
- **Incidencia P0 — pérdida de registros previos tras instalar el APK:**
  - **Causa raíz confirmada:** La ejecución de `flutter install --debug -d 10.0.0.5:33285` ejecutó automáticamente `Uninstalling old version...` (`adb uninstall com.equipo4.fitlife`) antes de intentar la instalación, eliminando `/data/user/0/com.equipo4.fitlife` (`fitlife.db` y `SharedPreferences`). Confirmado mediante `adb shell dumpsys package com.equipo4.fitlife` (`firstInstallTime=2026-11-29 23:09:35`, `userId=10548`, `applicationId=com.equipo4.fitlife`).
  - **Revisión de código:** `AppDatabase` (`fitlife.db` v1) y `ProfileRepository` no contienen llamadas destructivas (`deleteDatabase`, `clear`, `onUpgrade` destructivo).
  - **Regla operativa:** No utilizar `flutter install` sobre instalaciones con datos de usuario; emplear `adb install -r` con la misma firma.
- **Pendientes en dispositivo físico:** Cambio real de día con la app en memoria, lectura completa con **TalkBack**, escalado físico de texto y primera instalación limpia en entorno independiente.

---

## 5. Validación física E03 en Xiaomi Redmi Note 9 (commit `ac36496`)

- **Instalación:** `adb -s 10.0.0.5:33285 install -r build\app\outputs\flutter-apk\app-debug.apk` → `Success` (`firstInstallTime=2026-11-29 23:09:35`, `lastUpdateTime=2026-11-29 23:37:57`).
- **Resultado:** **15/15 comprobaciones manuales aprobadas**:
  - Conservación de peso, hidratación y actividades tras actualizar mediante `adb install -r`.
  - Splash con logotipo oficial, sin pantalla blanca prolongada y con transición fluida.
  - Acceso al onboarding desde Perfil y ajustes, formularios legibles y selección de objetivos.
  - Selección de las tres siluetas y aplicación correcta en `Hoy`.
  - Persistencia de preferencias al reiniciar.
  - Modo oscuro más neutro, identidad visual satisfactoria y ausencia de errores durante los cambios de tema.

---

## 6. Matriz física de accesibilidad (E04c — estado actual)

| Caso | Descripción | Estado en Redmi / Emulador |
|---|---|---|
| A01 · Escalado físico | `320/360 dp`, texto `100% / 130% / 200%`, claro y oscuro | Automatizado en widget tests; **pendiente físico** |
| A02 · Contraste | Texto normal `>= 4,5:1` y grande `>= 3:1` | Calculado en tokens y validado con `textContrastGuideline` en onboarding; **pendiente revisión bajo brillo real** |
| A03 · Tacto | Objetivos `>= 48×48 dp` | Validado con `androidTapTargetGuideline` en Hoy y onboarding |
| A04 · TalkBack | Recorrido completo (`L M W J V S D`, selectores, onboarding, Ajustes, gráficas) | **Pendiente TalkBack real** en Redmi |
| A05 · Teclado e IME | Formulario Ajustes y onboarding con teclado visible | **Pendiente IME físico** |
| E04 · Cambio de día y primera instalación | Cambio real de medianoche en memoria e instalación limpia en entorno aislado | **Pendiente** (no usar teléfono con datos para instalación limpia) |
