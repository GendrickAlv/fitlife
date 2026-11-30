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

## 4. Verificaciones físicas pendientes en el Redmi (`fix/ui-accessibility`)

1. Instalar el APK generado desde `fix/ui-accessibility` en el teléfono Redmi.
2. Verificar visualmente en claro y oscuro: calendario `L M W J V S D`, márgenes de `16 dp` en Inicio, altura uniforme de selectores y contraste de días futuros.
3. Probar cambio dinámico de tema del sistema (oscuro ↔ claro) estando en `Progreso > Actividad` con `Ver minutos y calorías por fecha` expandido.
4. Validar lectura con **TalkBack** y escalado de texto del sistema (`100%`, `130%`, `200%`).
