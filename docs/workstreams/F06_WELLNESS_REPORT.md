# FitLife · Informe de Trabajo F06 (Módulo independiente de Bienestar · RF-11)

- **Rama:** `feature/wellness-content`
- **Commit base:** `fcf9c23`
- **Fecha:** 30 de noviembre de 2026
- **Requisito cubierto:** `RF-11` (consejos breves educativos con contexto, aplicabilidad y fuente verificada, 100 % offline)

---

## 1. Resumen e implementación realizada

Se desarrolló de forma independiente el módulo educativo de bienestar dentro de `lib/features/wellness/`, sin modificar archivos compartidos (`lib/core/`, `lib/widgets/`), navegación principal, onboarding, perfil ni dependencias (`pubspec.yaml` / `pubspec.lock`).

### Archivos creados
- **Modelos y catálogo offline (`lib/features/wellness/`):**
  - `lib/features/wellness/models/wellness_category.dart` — enum `WellnessCategory` con las 6 categorías (`hydration`, `training`, `rest`, `recovery`, `mobility`, `dailyActivity`), etiquetas en español, iconos Material y acentos/superficies derivados de `AppColors.of(context)` y `Theme.of(context).colorScheme`.
  - `lib/features/wellness/models/wellness_tip.dart` — modelo inmutable `WellnessTip` con validación estricta `hasApprovedSource` (exige aprobación, contenido completo, `primarySource`, `institution`, URL `https://` válida, fecha de consulta/revisión y `applicability`).
  - `lib/features/wellness/data/wellness_catalog.dart` — catálogo local `WellnessCatalog` con 15 consejos curados y verificados en vivo (`rawEntries`), filtrado estricto `approvedTips(...)`, filtro por categoría `byCategory(...)` y selección determinista diaria `featuredTipForDate({DateTime? clock, List<WellnessTip>? entries})` basada en calendario UTC sin depender de `DateTime.now()` fijo.
- **Vistas y componentes (`lib/features/wellness/`):**
  - `lib/features/wellness/widgets/wellness_illustration.dart` — `WellnessIllustration` con `CustomPainter` plano por categoría (sin emojis, degradados, neón ni 3D), excluido de semántica para evitar redundancia.
  - `lib/features/wellness/widgets/featured_wellness_card.dart` — tarjeta `FeaturedWellnessCard` para el consejo del día con `Text.rich` + `WidgetSpan` para evitar desbordamientos al 200 %.
  - `lib/features/wellness/widgets/wellness_tip_card.dart` — tarjeta de catálogo `WellnessTipCard` con área táctil ≥48 dp y etiqueta semántica completa.
  - `lib/features/wellness/screens/wellness_catalog_screen.dart` — `WellnessCatalogScreen` con aviso offline/educativo, consejo del día inyectable (`currentDate`), chips de filtro por categoría (`Wrap` + `MaterialTapTargetSize.padded` y modo compacto a escala >140 %) y lista de consejos filtrados o `EmptyState`.
  - `lib/features/wellness/screens/wellness_tip_detail_screen.dart` — `WellnessTipDetailScreen` con bloqueo defensivo ante entradas no aprobadas, puntos clave, guía educativa, bloque de aplicabilidad/límites, ficha científica completa (`primarySource`, `institution`, `formattedReviewedDate`, `sourceUrl` seleccionable) y acción `Copiar enlace` offline al portapapeles.
  - `lib/features/wellness/wellness.dart` — archivo barril de exportación pública del módulo.
- **Pruebas y documentación:**
  - `test/wellness/wellness_catalog_test.dart`
  - `test/wellness/wellness_screens_test.dart`
  - `docs/research/WELLNESS_SOURCES.md`
  - `docs/workstreams/F06_WELLNESS_REPORT.md`

---

## 2. Cumplimiento RF-11 y reglas de diseño

- **100 % offline:** Los 15 consejos residen en datos Dart inmutables (`WellnessCatalog.rawEntries`); no hay llamadas de red, IA ni persistencia nueva.
- **Trazabilidad científica verificada:** Todas las cifras y referencias se comprobaron mediante búsqueda web en vivo el 30 de noviembre de 2026 frente a OMS, CDC, EFSA, NIH/NHLBI, ACSM, AASM/SRS y revisiones/metaanálisis revisados por pares (*The BMJ*, *The Lancet Public Health*, *Sports Medicine*, *Frontiers in Physiology*, *APNM*), documentadas en `docs/research/WELLNESS_SOURCES.md`.
- **Exclusión automática de entradas incompletas:** Tanto `WellnessCatalog.approvedTips` como `WellnessCatalogScreen` y `WellnessTipDetailScreen` excluyen o bloquean cualquier consejo con `isApproved == false` o con ausencia/invalidez de fuente primaria, institución, URL HTTPS, fecha de revisión o aplicabilidad.
- **Sin prescripciones médicas ni nutricionales individualizadas:** Cada ficha presenta intervalos orientativos poblacionales y explicita sus límites y cuándo consultar con profesionales sanitarios.
- **Contrato técnico:** Importación exclusiva de `package:material_ui/material_ui.dart` para Material (más `package:flutter/services.dart` solo para `Clipboard` en detalle), reutilización en solo lectura de `AppTheme`, `AppColors.of(context)`, `PageWidth`, `SectionHeader` y `EmptyState`.

---

## 3. Contrato de integración futuro (pendiente de Fase de integración)

Para mantener intactos `app.dart`, `home_shell.dart`, `dashboard_screen.dart` y `lib/core/routes.dart` en esta rama independiente, el módulo expone su punto de entrada listo para conectar:

### Importación única
```dart
import 'package:fitlife/features/wellness/wellness.dart';
```

### Opción A · Ruta nombrada en `AppRoutes` (`lib/core/routes.dart`)
- **Constante sugerida:** `static const wellness = '/wellness';`
- **Entrada en `AppRoutes.table`:**
  ```dart
  wellness: (_) => const WellnessCatalogScreen(),
  ```
- **Navegación desde `Inicio` u otro acceso secundario:**
  ```dart
  Navigator.pushNamed(context, AppRoutes.wellness);
  ```

### Opción B · Navegación directa o tarjeta previa en `DashboardScreen`
- Para abrir el catálogo completo:
  ```dart
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => const WellnessCatalogScreen(),
    ),
  );
  ```
- Para previsualizar el consejo del día en `Hoy` sin conectar red ni estado global:
  ```dart
  final featuredTip = WellnessCatalog.featuredTipForDate(clock: selectedDate);
  // Si featuredTip != null, renderizar FeaturedWellnessCard(
  //   tip: featuredTip,
  //   onTap: () => Navigator.of(context).push(
  //     MaterialPageRoute<void>(
  //       builder: (_) => WellnessTipDetailScreen(tip: featuredTip),
  //     ),
  //   ),
  // )
  ```
- **Parámetros opcionales de `WellnessCatalogScreen`:**
  - `DateTime? currentDate` — sustituye el reloj del sistema en pruebas o al vincularlo con la fecha seleccionada de `Hoy`.
  - `List<WellnessTip>? tips` — permite inyectar subconjuntos en pruebas.
  - `WellnessCategory? initialCategory` — permite abrir el catálogo prefiltrado por categoría (p. ej. `WellnessCategory.hydration` desde la vista de Hidratación).

---

## 4. Verificación ejecutada y resultados reales

### Entorno y comandos
- Sistema operativo de ejecución: Windows (runner local `flutter_test` con Flutter `3.50.1` / Dart `3.14.0`).
- Resolución inicial de paquetes sin modificar `pubspec.lock`:
  - `$env:FLUTTER_WINDOWS='false'; flutter pub get --enforce-lockfile` → código de salida `0`.
- Análisis estático:
  - `flutter analyze --no-pub` → **`No issues found!`** (`0` errores, `0` advertencias).
- Pruebas unitarias y de widgets del módulo (`test/wellness/`):
  - `flutter test --no-pub test/wellness/` → **17/17 pruebas aprobadas** (`wellness_catalog_test.dart`: 8 pruebas; `wellness_screens_test.dart`: 9 pruebas).
  - Cobertura verificada:
    1. Integridad del catálogo (15 consejos únicos, ≥2 por cada una de las 6 categorías, campos RF-11 completos y URLs HTTPS directas).
    2. Exclusión de entradas no aprobadas o con metadatos/URL inválidos tanto en `WellnessCatalog` como en `WellnessCatalogScreen` y `WellnessTipDetailScreen`.
    3. Selección determinista por fecha usando parámetro `clock` / `currentDate` (mismo resultado dentro del mismo día, rotación consecutiva sin repeticiones adyacentes, ciclo completo y fechas previas a 2026).
    4. Filtros por categoría, restablecimiento con `Todos` y `EmptyState`, y navegación catálogo → detalle con copiado de enlace al portapapeles.
    5. Renderizado sin excepciones en `AppTheme.light` y `AppTheme.dark`.
    6. Renderizado sin desbordamientos en `360×800 dp` a escalas de texto `100 %`, `130 %` y `200 %`, verificando área táctil mínima `≥48 dp`.
- Suite completa del repositorio:
  - `flutter test --no-pub` → **129/129 pruebas aprobadas** (`112` existentes + `17` nuevas de bienestar).

### Pendientes fuera del alcance de esta rama
- Integración del acceso en `AppRoutes` y `Inicio` (cuando el equipo apruebe el punto de entrada).
- Validación visual manual en dispositivo físico Android (incluyendo TalkBack y escalado físico del sistema).
