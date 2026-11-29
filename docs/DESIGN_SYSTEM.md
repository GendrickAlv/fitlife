# Sistema de diseño de FitLife

El tema de Fase 03 usa roles explícitos de Material 3. `AppTheme` concentra las superficies, la jerarquía y los componentes. `AppColors` concentra los acentos de las métricas. Las decisiones visuales se pueden revisar con las pantallas implementadas y el equipo. [Tema](../lib/core/theme/app_theme.dart) · [Reglas de diseño](DESIGN_RULES.md)

## Color

| Rol | Claro | Oscuro |
|---|---|---|
| Fondo de pantalla | `#F6F8F4` | `#121413` |
| Superficie base | `#FFFFFF` | `#1D201E` |
| Superficie suave | `#EFF1EF` | `#282C29` |
| Superficie elevada | `#E4E8E4` | `#303632` |
| Texto principal | `#191C1B` | `#F2F4F1` |
| Texto secundario | `#626966` | `#A7AFA8` |
| Acción principal | `#205344` | `#8FBEA2` |
| Texto sobre acción principal | `#FFFFFF` | `#15241B` |
| Selección y texto de marca | `#E8EFE6` / `#205344` | `#28382F` / `#CAE8D5` |
| Contorno de campo y divisor | `#737C75` / `#DCE2DB` | `#828E85` / `#3B423D` |
| Borde de error | `#9E2927` | `#FFB4AC` |
| Superficie y texto de aviso | `#FCE5E1` / `#711E1C` | `#492827` / `#FFD9D4` |
| Silueta base | `#CFD7D3` | `#45504A` |

| Métrica | Acento y superficie clara | Acento y superficie oscura |
|---|---|---|
| Hidratación | `#246B92` / `#E0EEF5` | `#8FC9E7` / `#233440` |
| Peso | `#515B65` / `#E9ECEF` | `#CAD1D8` / `#303438` |
| Pasos | `#3B6960` / `#E3EEEA` | `#9BCBBF` / `#263933` |
| Entrenamiento | `#8A5132` / `#F3E7DC` | `#E5B58F` / `#3C3028` |

Los días con actividad usan verde bosque con números blancos en ambos temas. El borde indica el día seleccionado y el subrayado señala hoy. Los acentos en gráficas acompañan etiquetas o valores legibles. El peso y sus cambios usan una presentación neutral.

## Tipografía y componentes

- Material 3 aporta la familia base. El render de Android usa Roboto y el sistema resuelve las fuentes de cada plataforma. Las cifras destacadas a 36 sp activan dígitos tabulares. La jerarquía usa 28/24 sp para encabezados, 20/16 sp para títulos y 16/14/13 sp para texto. Los encabezados usan peso 700 y los títulos de fila, 600.
- Los márgenes usuales son 16 dp y Hoy usa 12 dp a cada lado para el calendario. Las separaciones habituales son 8, 12, 16 y 24 dp. Los radios de campos, botones, tarjetas y selector son 12 dp. Las superficies usan relleno plano y divisores finos.
- Los botones estándar reservan 48 dp de área táctil. El selector de Hoy usa celdas de al menos 48 × 60 dp. El calendario permite desplazamiento horizontal si siete celdas de 48 dp exceden el ancho. Los campos en pares pasan a columna con texto ampliado. Las áreas de lectura se acotan a 640 dp y Hoy a 560 dp.
- La barra conserva icono y etiqueta. Los filtros señalan su selección con texto o marca de Material además del color. Los avisos de datos separan carga, ausencia de registros y fallo, con una acción de recarga cuando aplica. Las series en gráficas tienen fecha y valor accesibles mediante listas o leyendas.
- Los cambios de selector y silueta duran 210 y 220 ms. La preferencia de movimiento reducido aplica los estados finales de inmediato en Hoy.

## Marca

El encabezado usa `fitlife_logo_horizontal_light.png` y `fitlife_logo_horizontal_dark.png` según tema. El diálogo Acerca de emplea el símbolo en la variante correspondiente. `FitLifeMark` mantiene proporciones y transparencia del archivo original. Los catorce PNG oficiales se declaran en `pubspec.yaml`.

Android usa las cinco densidades del ícono clásico y el foreground oficial sobre `#205344` para el ícono adaptativo desde API 26. Se midió un dibujo central de 560 × 432 px de 1024 × 1024 px, equivalente a unos 59 × 46 dp de 108 × 108 dp. El recurso queda centrado dentro del cuadrado seguro de 66 × 66 dp. El recorte por launcher queda para la prueba en un teléfono. [Recursos](../README_BRANDING.md) · [Especificación de Android](https://developer.android.com/develop/ui/compose/system/icon_design_adaptive)

## Contraste calculado

Ratios de luminancia relativa sRGB para colores opacos, redondeados a dos decimales. La medición se limita a estos pares de la implementación. Los estados deshabilitados y la lectura con TalkBack se comprueban por separado en el protocolo. [WCAG 2.2](https://www.w3.org/TR/WCAG22/)

| Par | Claro | Oscuro |
|---|---:|---:|
| Texto principal sobre fondo | 16,07:1 | 16,72:1 |
| Texto secundario sobre fondo | 5,27:1 | 8,23:1 |
| Texto secundario sobre tarjeta | 5,63:1 | 7,31:1 |
| Texto del botón primario | 8,82:1 | 7,73:1 |
| Texto del error | 9,15:1 | 9,98:1 |
| Azul de agua sobre su superficie | 4,93:1 | 7,13:1 |
| Pizarra de peso sobre su superficie | 5,84:1 | 8,14:1 |
| Acento de pasos sobre su superficie | 5,24:1 | 6,81:1 |
| Acento de entrenamiento sobre su superficie | 5,23:1 | 6,89:1 |
| Contorno de campo sobre superficie | 4,31:1 | 4,82:1 |
| Número de día con actividad | 8,82:1 | 8,82:1 |
