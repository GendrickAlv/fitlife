# FitLife — Reglas permanentes de diseño y redacción

Versión 0.1 · Propuesta de trabajo para Fase 03 y posteriores · Equipo 4

## 1. Propósito y aplicación

FitLife es una aplicación Android de bienestar, entrenamiento y hábitos, escrita en Flutter y Dart, en español. Debe ser profesional, propia, legible y fácil de usar por personas con distinta edad, capacidad y experiencia. El objetivo no es ocultar el uso de IA, sino evitar que se delegue el criterio de diseño a patrones repetitivos sin revisión humana.

Este archivo convierte las preferencias expresadas por el equipo en restricciones de diseño para Codex. Incorporar `docs/DESIGN_RULES.md` al repositorio, enlazarlo en `AGENTS.md` y consultarlo junto a `docs/CONTRACT.md`, `docs/REQUIREMENTS.md`, `docs/USER_FLOWS.md`, `docs/ux/WIREFRAMES.md`, `docs/TEST_PLAN.md` y `docs/DECISIONS.md`. No sustituye requisitos ni autoriza cambios funcionales fuera de fase. Si existe una discrepancia de diseño, registrar la propuesta y solicitar aprobación antes de modificar masivamente la UI. La dirección cromática se ajusta a la preferencia más reciente: verde de marca, neutrales en texto y fondo, oscuro grafito; los valores exactos y la tipografía aún deben aprobarse en F03. Actualizar D-04 al aprobar, no alterar el historial de decisiones.

## 2. Hallazgos de partida

Fuente: cinco capturas históricas de `docs/screenshots/` y código del ZIP original. No representan una auditoría de la versión actual ejecutada. El informe F02 señala que su revisión fue documental/estática.

- Inicio: saludo «Buenas tardes, Atleta», bloque de anillos, cuadrícula de tarjetas y atajos debajo. `lib/core/constants.dart` contiene el nombre predeterminado `Atleta`; `lib/screens/dashboard/dashboard_metrics.dart` calcula el saludo según hora. No convertir una etiqueta predeterminada en un nombre auténtico.
- Rutinas: «Yoga y movilidad» con «Yoga · Principiante» y otra fila de metadatos pequeños. La categoría repite parte del título; la dificultad podría ser útil en una decisión, filtro o detalle. No eliminar datos ni filtros solo por simplificar el listado.
- Historial y Progreso: tarjetas, bordes, chips y pictogramas repetitivos; las cifras y gráficos deben dominar sobre adornos. Formulario: numerosos iconos, campos compactos y estados expresados con poca jerarquía.
- F02 (UX-01–UX-10): acciones frecuentes poco prioritarias, eliminación por gesto difícil de descubrir, gráficos sin alternativa suficiente, aumento de peso codificado como error, ajustes con icono y dependencia de formularios de rutina. Validar mediante las pruebas existentes, no tratar hipótesis como datos medidos.

## 3. Identidad cromática y roles

Color de marca: `#205344` (verde bosque). Evitar neones, saturación alta, texto verde generalizado, tintes verdes automáticos en toda superficie, degradados decorativos y brillos. El verde debe señalar identidad, selección, acción principal o progreso pertinente, no decorar cada bloque. No imponer una proporción exacta universal; la inspección visual debe confirmar que predomina el fondo neutro y destaca la acción.

| Rol | Claro (propuesta) | Oscuro (propuesta) |
|---|---|---|
| Fondo | #F6F8F4 | #121413 |
| Superficie | #FFFFFF | #1D201E |
| Superficie secundaria/elevada | #E8EFE6 (puntual) | #282C29 |
| Texto principal | #191C1B | #F2F4F1 |
| Texto secundario | #626966 | #A7AFA8 |
| Acción principal / selección | #205344 | #8FBEA2 |
| Texto sobre acción principal | #FFFFFF | #15241B |
| Divisor decorativo | #DCE2DB | #3B423D |
| Verde de apoyo (no texto pequeño sin medir) | #478268 | #8FBEA2 |
| Salvia de apoyo | #B9CDB8 | definir por rol y prueba |

- Hidratación puede usar azul apagado; entrenamiento terracota o verde, solo donde aporte orientación. Validar pares antes de aprobar. Error, aviso, éxito e información tienen roles independientes; verde no significa siempre éxito ni rojo siempre aumento de peso. No transmitir estados solo por color.
- El modo oscuro es grafito, no un fondo verde oscuro. No usar inversión mecánica, ni superponer tintes de marca a toda superficie. Configurar explícitamente los roles `surface`, `onSurface`, `primary`, `onPrimary`, `surfaceTint` y roles de contenedores/estados pertinentes; revisar qué componentes de Material heredan tinte o elevación. Mantener preferencia Sistema/Claro/Oscuro.
- Cálculos WCAG de pares sólidos propuestos: texto principal/fondo claro 16.07:1; secundario/fondo claro 5.27:1; blanco/acción clara 8.82:1; texto principal/fondo oscuro 16.72:1; secundario/superficie oscura 7.31:1; texto sobre acento oscuro 7.73:1. Verde de apoyo #478268 sobre #F6F8F4 da 4.22:1: no usar para texto normal en ese fondo. Estos cálculos no certifican la UI final ni los estados compuestos.
- Los divisores decorativos pueden ser sutiles; límites, foco y elementos gráficos indispensables deben ser perceptibles (objetivo 3:1 según WCAG 1.4.11 cuando corresponda). No confundir borde decorativo con límite necesario de un control.

## 4. Tipografía, jerarquía y composición

- Una familia sans serif legible como base; Manrope, Inter o la tipografía del sistema son candidatas. Comparar en prototipo; no introducir una segunda familia salvo que un titular editorial aislado o el logotipo lo justifiquen. No usar serif, cursiva, mayúsculas o espaciado exagerado como recurso automático. Fuentes externas empaquetadas localmente con licencia y respaldo; no depender de descargas al arrancar.
- Propuesta inicial de roles: título de pantalla 26–30 sp, sección 20–22 sp, cuerpo 16 sp, etiqueta secundaria útil 14 sp, metadato excepcional 12–13 sp si sigue siendo legible; cifras destacadas 30–36 sp cuando sean la información principal. Son puntos de partida, no tamaños fijos que bloqueen escala del sistema. Pesos 400/500/600/700; evitar 100–300 para lectura cotidiana, especialmente en texto pequeño. Usar cifras tabulares cuando ayuden a comparar o en temporizadores.
- Texto principal neutro. Texto secundario gris legible. El contraste no se consigue haciendo toda la interfaz verde. Evitar opacidad arbitraria en textos y etiquetas.
- No añadir subtítulo sistemático debajo de cada título. Conservar fecha, unidad, dificultad, origen, estado, instrucciones y ayuda cuando cambien una decisión o eviten errores. No esconder etiquetas de campos ni mensajes esenciales por estética.
- Una acción dominante por contexto de pantalla; acciones secundarias con menor énfasis sin sacrificar legibilidad. Variar la composición según el trabajo: listas para historial, cifras y gráficos para progreso, formularios simples para registro, controles grandes para sesión activa. No convertir cada sección en una tarjeta.
- Espaciado inicial 4/8/12/16/24/32 dp, márgenes laterales 16–24 dp según pantalla, radios moderados (8–16 dp como base). Usar píldoras solo cuando tengan sentido como filtros o chips. No anidar tarjeta dentro de tarjeta, añadir sombras difusas generalizadas o usar bordes en todos los elementos. No eliminar separación cuando resulte necesaria para identificar una acción.
- No llenar el espacio disponible por obligación. Permitir que una pantalla respire. Evitar bloques hero decorativos grandes que desplacen registros esenciales, cuadrículas genéricas de KPI, barras de progreso para datos sin meta, y gráficos de relleno o con números ficticios en producción.
- Consistencia entre pantallas: roles, márgenes, componentes y lenguaje compartidos; no imponer una composición idéntica a tareas diferentes. Mantener acciones esenciales accesibles al ampliar texto o activar teclado; scroll cuando corresponda.

## 5. Iconos, recursos y movimiento

- No usar emojis en títulos, navegación, etiquetas, botones, saludos ni filas estándar. Excepción deliberada: celebración o ilustración puntual aprobada, sin sustituir texto o significado. No agregar emojis como sustituto de un recurso visual.
- Usar una sola familia de iconos coherente (preferir la existente si cumple; no sumar paquetes sin justificar). Evitar mezclar estilos rellenos, contorno, 3D y emoji sin una función. No colocar un icono delante de cada campo o cada dato. Emplear icono donde facilite reconocimiento, navegación o acción.
- Etiquetas visibles en navegación inferior, Perfil y ajustes, acciones importantes o ambiguas. Controles solo con icono familiares requieren tooltip y nombre semántico accesible. Nunca depender solo de gestos, color o pictogramas para borrar, editar o identificar estados.
- Imágenes o ilustraciones únicamente cuando aportan comprensión (ejercicio, orientación inicial, etc.). Usar recursos originales o con licencia y procedencia registrada. No copiar logotipos ni pantallas de terceros. No descargar imágenes arbitrarias en tiempo de ejecución.
- Animación breve, funcional y reducible; evitar confeti sistemático, gradientes animados, pulso perpetuo, parallax y brillos. Respetar la preferencia de movimiento reducido. Un temporizador funcional no se confunde con una animación decorativa.

## 6. Voz y redacción de interfaz

Español natural y neutro, directo, respetuoso, sin expresiones artificiales de entrenador. Redacción breve, no telegráfica al punto de perder significado. Títulos y etiquetas en estilo oración, verbos concretos para botones. No repetir lo que ya expresa la pantalla. No inventar nombres, roles, rachas, consejos o logros.

| Evitar | Preferir / condición |
|---|---|
| Buenas tardes, Atleta | Buenas tardes, si no hay nombre real; Buenas tardes, Ana, si el usuario eligió ese nombre. O un encabezado Hoy si no aporta saludo. |
| Yoga y movilidad / Yoga · Principiante | Yoga y movilidad / 25 min · 4 ejercicios (solo si son datos reales del ejemplo); dificultad en filtro/detalle si no es necesaria para decidir. Conservarla visible si la prueba muestra que importa. |
| Hidratación / Mantente hidratado y mejora tu bienestar día a día | Hidratación / total y meta reales cuando existan. |
| Mis rutinas / Gestiona y personaliza tus entrenamientos | Mis rutinas / acción Nueva rutina. |
| ¡Estás arrasando! / ¡Vamos, campeón! | 2 de 3 entrenamientos, sin juicio ni falsa motivación. |
| Error al guardar (cuando la escritura sí se confirmó) | La toma se guardó. Actualizar lista (solo cuando el estado real lo permita; F04). |
| Peso aumentado en rojo | +0,5 kg respecto al registro anterior, con fechas y unidad, sin juicio. |
| No hay datos (ante fallo de lectura) | No se pudieron cargar los registros. Reintentar. |
| Guardar cambios de tu perfil personal | Guardar perfil. |

- Saludo: si el perfil no tiene nombre elegido, no mostrar el valor heredado «Atleta» como identidad; no sobrescribir nombres reales ni ejecutar una migración destructiva. Revisar cómo se distingue valor predeterminado de valor elegido; si no es posible, preferir un encabezado neutral universal y documentar. Actualizar tests que actualmente esperan «Atleta» de forma intencional, sin eliminar cobertura del saludo.
- Eliminar eslóganes, subtítulos promocionales y frases motivacionales automáticas en pantallas de uso diario. Un consejo científico voluntario y contextual de F06 es distinto de decoración. Mostrar fuente al ampliar.
- No ocultar información importante: etiquetas de formulario, unidades kg/ml/min, fecha, origen del sensor, límites de estimación, errores, confirmación, accesibilidad semántica, estado de guardado. Textos breves de estado vacío deben explicar cómo empezar si no es evidente.
- Los mensajes de error serán específicos y próximos al campo, sin culpar. El botón de reintentar debe reflejar si se necesita escritura o lectura. Si la arquitectura aún no distingue ambos estados, no simularlo en UI: mantener deuda D-10 para F04.
- No mostrar funcionalidades futuras con botones activos, valores de muestra, promesas de IA, gráficos estáticos o metas inventadas. Mantener acceso a registro retrospectivo y módulos actuales hasta implementar sustitutos.

## 7. Aplicación por pantalla

- **Hoy**: acción rápida +250 ml y registro de peso visibles, resumen breve y ruta a pasos/retos/perfil. Una jerarquía clara, no tres anillos más cuadrícula de cuatro tarjetas más otros KPI repetidos. Sin eslogan cotidiano, avatar genérico o saludo ficticio. No presentar Deshacer hasta que exista operación real.
- **Entrenar**: lista de rutinas, búsqueda, favoritas y creación; destacar nombre y datos que ayudan a elegir. No repetir categoría con el título. Mantener acceso a detalle, filtros y registro retrospectivo. Sesión libre, plantillas y biblioteca pertenecen a F05.
- **Registro**: filas separadas por fecha, unidades legibles, acciones de edición/eliminación descubribles. Mantener filtros y posición cuando se vuelva del detalle. No sumar una tarjeta por cada registro si una fila es suficiente.
- **Progreso**: período, unidad, cifra, gráfica cuando hay datos, resumen y alternativa por fecha. No mezclar colores saturados para cada serie sin significado. Peso neutral. Nuevos agregados quedan en F06.
- **Hidratación y peso**: reducir pasos; no ocultar cantidad personalizada o correcciones. Fecha, unidades y validaciones son imprescindibles. No cambiar límites ni prescribir metas de salud por razones visuales.
- **Perfil y ajustes**: grupos simples con títulos y etiquetas, no tarjetas con descripciones repetitivas. Mantener selector de tema y accesos secundarios.
- **Sesión activa F05**: lectura rápida, campos grandes, controles de pausa/finalización visibles, series y descanso funcionales; nada decorativo que interfiera con entrenamiento.

## 8. Implementación Flutter y control de cambios

- Centralizar tokens en `lib/core/theme/` y estilos semánticos en `ThemeData`, `ColorScheme`, `TextTheme` y extensiones solo cuando estén justificadas. Usar componentes existentes antes de crear variantes. Evitar `Color(0x...)` dispersos en pantallas, tamaños fijos de contenedores de texto y copias de widgets casi idénticos. No usar un componente universal para todo.
- Conservar Flutter/Dart, Provider, SQLite, SharedPreferences, `material_ui` y el contrato de imports hasta decisión explícita. No agregar dependencias solo para estética sin comprobar licencias, mantenimiento y beneficio. No cambiar modelos, repositorios, persistencia o lógica de sensores durante F03 por motivos cosméticos.
- Antes de implementar masivamente: capturas reales de base si el entorno permite; prototipo de Hoy y Entrenar, claro/oscuro con los mismos datos ficticios; comparar con F02 y revisar con equipo. Crear y probar sistema de diseño; integrar navegación y Hoy después de aprobación. Mantener rutas existentes y sus equivalencias. No borrar Más hasta comprobar acceso a todos sus destinos; conservar `IndexedStack` o mecanismo equivalente de estado.
- Registrar cambios y decisiones, no hacer push/merge sin autorización. No ejecutar F04–F09 de forma implícita. Si un problema de UI revela un defecto de lógica, reproducir, registrar y corregir solo si corresponde al alcance autorizado. Mantener `flutter analyze`, `flutter test`, build APK debug y revisión visual por fase; documentar comandos, códigos y bloqueos reales.

## 9. Criterios de revisión (no son resultados medidos)

Para cada pantalla modificada, adjuntar antes/después cuando exista ejecución; identificar commit, dispositivo, ancho y escala. Usar datos ficticios. Si no se puede capturar, declarar pendiente y no presentar prototipo como screenshot. Revisar al menos 360×800 dp y otra pantalla, claro/oscuro y escalas 100/130/200%, teclado, retroceso y TalkBack cuando disponible.

- [ ] ¿La acción principal se reconoce sin leer un párrafo? ¿Las secundarias siguen siendo descubribles?
- [ ] ¿El texto tiene una función? ¿Se puede retirar un subtítulo, icono o tarjeta sin perder información o capacidad de completar la tarea?
- [ ] ¿Los textos principales son neutros y el verde está reservado a roles intencionales? ¿El oscuro es grafito?
- [ ] ¿Hay una jerarquía tipográfica clara, sin textos finos ni minúsculos para datos esenciales? ¿No se recorta contenido con escala del sistema?
- [ ] ¿No hay emojis decorativos, degradados, neón, sombras excesivas ni indicadores sin objetivo real?
- [ ] ¿Se cumplen contraste 4.5:1 para texto normal y 3:1 para texto grande según WCAG, y contraste no textual donde aplique? ¿Se midieron estados reales, incluyendo foco/selección/error?
- [ ] ¿Acciones táctiles objetivo >=48×48 dp, etiquetas, Semantics y Tooltips correctos? ¿Se puede editar y borrar sin depender del gesto? ¿Existe alternativa textual al gráfico?
- [ ] ¿La interfaz comunica estados vacío, carga, error y guardado verdaderos y distintos? ¿No hay botones falsos ni números ficticios?
- [ ] ¿Los CRUD, rutas secundarias, filtros, perfil y tema siguen funcionando? ¿No se perdió información útil por simplificar?
- [ ] ¿Se verificaron pruebas de regresión, capturas y criterios aplicables A01–A06/U01–U08 de TEST_PLAN? ¿Se documentaron las pruebas manuales pendientes?

Usar objetivos internos de F02: éxito sin ayuda >=90%, SUS >=80/100, cero fallos críticos; no afirmar cumplimiento hasta ejecutar el protocolo. Comparar U01/U02/U08 para F03; mantener las demás tareas en su fase. La aprobación visual humana no equivale a certificación de accesibilidad.

## 10. Referencias y fundamento

Las reglas de color, estilo y voz son decisiones propuestas de FitLife, no normas universales ni evidencia de autoría por IA. Las referencias siguientes respaldan principios generales de jerarquía, concisión, consistencia y accesibilidad. Consultadas 29 de noviembre de 2026, fecha de la conversación.

- Nielsen Norman Group, 10 Usability Heuristics: https://www.nngroup.com/articles/ten-usability-heuristics/
- Nielsen Norman Group, Aesthetic and Minimalist Design: https://www.nngroup.com/articles/aesthetic-minimalist-design/
- Nielsen Norman Group, Icon Usability: https://www.nngroup.com/articles/icon-usability/
- Apple HIG, Writing: https://developer.apple.com/design/human-interface-guidelines/writing
- Apple HIG, Typography: https://developer.apple.com/design/human-interface-guidelines/typography
- Apple WWDC25, Make a big impact with small writing changes: https://developer.apple.com/videos/play/wwdc2025/404/
- Android Developers, Material 3 theming and accessible color roles: https://developer.android.com/codelabs/m3-design-theming
- Flutter, Accessibility: https://docs.flutter.dev/ui/accessibility
- W3C, WCAG 2.2: https://www.w3.org/TR/WCAG22/ (referencia de criterios adaptados a una app móvil; no declaración de conformidad).
- Fuentes internas: capturas originales, UX_RESEARCH.md, WIREFRAMES.md, REQUIREMENTS.md, TEST_PLAN.md, DECISIONS.md y PHASE_02_REPORT.md. El código actualizado y los resultados de usuarios aún requieren verificación.

## 11. Adenda de dirección visual — 29 de noviembre de 2026

Esta adenda refleja las preferencias más recientes del equipo. Prevalece sobre ejemplos estéticos anteriores; no invalida los criterios funcionales o de accesibilidad. La F03 ampliada autoriza una primera implementación integral y reversible, con revisión humana posterior, según `FASE_03_CODEX.md`.

- Usar el logo FitLife oficial del ZIP de marca: dos trazos verdes con dirección hacia delante. No reconstruir el logo desde los mockups. Conservar variantes para claro/oscuro/monocromo.
- La maqueta `ux/references/HOME_APPROVED.png` es referencia principal de composición de Hoy. No copiar sus gradientes residuales, fondo decorativo, barra del sistema ni duplicación de datos. Priorizar las especificaciones de interacción de F03.
- Silueta frontal centrada, vectorial plana, sin brillo, volumen, sombras, texturas ni fotos. La hidratación se representa con un relleno azul sólido de abajo arriba según el porcentaje de la meta registrada, no como una medición del organismo. Peso: figura neutral, valor y meta opcional, sin deformarla según kg. Pasos: pies/piernas resaltados de manera plana. Entrenamiento: acento genérico sin afirmar músculos trabajados si no existen datos.
- Calendario de lunes a domingo, iniciales **L M W J V S D** y fechas reales; sin X ni cotejos. Días con actividad, verde de marca sólido; selección independiente y semántica completa en español. La definición de actividad y el alcance de selección se documentan y prueban. No depender solo de color para el estado.
- Cuatro selectores bajo la figura: hidratación, peso, pasos, entrenamiento. El activo se ensancha mostrando etiqueta y valor, los otros mantienen icono y se recolocan. Tooltips, semántica, hit targets y alternativa de layout con texto ampliado. Transición corta, sin rebotes, reducible.
- Variar la paleta con neutrales y acentos semánticos (azul agua, gris/pizarra peso, verde azulado moderado pasos y terracota entrenamiento), no cuatro verdes diferentes. Inactivos neutros. La tabla de roles en FASE_03_CODEX define los valores iniciales; el sistema definitivo reflejará los contrastes y estilos implementados.
- No añadir fotografías de modelos reales ni generados como decoración. Ilustraciones de ejercicios solo cuando instruyan, con licencia y revisión; no son requisito de F03.
- Evitar login ficticio, campana sin funcionalidad, datos de relleno, rachas, consejos no verificados o botones de funciones futuras. Preservar el alcance académico y no añadir nutrición, autenticación ni nuevas integraciones por estética.
