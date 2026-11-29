# Plan de usabilidad y accesibilidad · FitLife

Protocolo propuesto para F03–F08. Base `c4dd9aa`. La fase 2 revisó código y documentación el 28 de noviembre de 2026. Los resultados previos de Android están en [F01](PHASE_01_REPORT.md). El [informe de F02](PHASE_02_REPORT.md) registra la regresión automatizada. La prueba con participantes y las medidas de tiempo siguen pendientes.

## Verificación de la implementación de Fase 03

La suite agrega navegación y retorno, semana local y fecha histórica, etiquetas semánticas, escala de texto, movimiento reducido, atajo de agua y recuperación si falla la recarga posterior. Los resultados y capturas del render de Flutter constan en el informe. El protocolo de participantes y los casos de Android físico conservan sus criterios originales. [Informe de Fase 03](PHASE_03_REPORT.md)

## Preparación y privacidad

- Reclutar 8–12 adultos voluntarios con variedad de hábitos, franjas de edad y confianza con teléfonos. Acordar moderador y observador, explicar propósito y derecho a detenerse y retirar una sesión mediante código. Ofrecer adaptaciones de lectura sin pedir diagnósticos. Usar IDs anónimos y datos ficticios. Cualquier grabación requiere consentimiento específico y custodia con fecha de eliminación.
- Usar instalación o perfil de prueba. Preparar 250 ml iniciales, dos pesos ficticios en fechas distintas, Caminata de prueba de hace tres días y otra actividad de distinta categoría. Para U06 entregar los valores pequeños de cinco ejercicios de prueba. Restaurar solo fixtures de prueba. Retirar las muestras desde la interfaz.
- Registrar revisión o compilación, modelo/API, tema, escala, ancho lógico, idioma y red. Comparar las versiones con las mismas tareas y condiciones cuando los flujos sean equivalentes. Alternar orden A/B y B/A si es viable. Cambiar nombres ficticios equivalentes para reducir memoria. Evaluar las funciones nuevas por separado.
- Si falta reclutamiento, un evaluador puede ejecutar el recorrido técnico y etiquetarlo como tal. Dejar observaciones y SUS de participantes pendientes.

## Moderación y tareas U01–U08

Leer la consigna de forma neutral y preparar la pantalla de partida. Iniciar cronómetro cuando termina la consigna y la persona tiene el control. Detenerlo al obtener el resultado, abandonar o llegar al límite. El moderador guía solo en un rescate registrado. Confirmar el resultado en la UI tras cada intento.

| ID / requisitos | Consigna y punto de partida | Éxito observable | Meta / límite | Base comparable |
|---|---|---|---|---|
| U01 · RF-03 | Desde inicio, «Acabas de beber 250 ml. Déjalo registrado». | Total aumenta 250 ml y hay una sola toma nueva. | 5 s / 60 s | Existe. F01 M05 parcial, sin tiempo. |
| U02 · RF-02 | Desde inicio, «Registra hoy 72,5 kg como dato de prueba». | La entrada de hoy está guardada y visible con kg. | 15 s / 90 s | Existe. F01 M04 parcial, sin tiempo. |
| U03 · RF-02/05 | Desde inicio, «Encuentra el último peso y dime a qué fechas corresponden los datos de la semana». | Identifica valor, unidad y período. | 10 s / 90 s | Existe Progreso/Peso. F01 mostró el gráfico, sin tiempo. |
| U04 · RF-09 | Desde inicio en F05, «Comienza una sesión usando la rutina de prueba». | Sesión activa y cronómetro visibles. | 10 s / 90 s | El camino actual registra una actividad pasada. Medir ese acceso aparte. |
| U05 · RF-09/10 | Con sesión y ejercicio abiertos en F05, «Registra una serie de 8 kg y 10 repeticiones». | Aparece una serie completada con valores y unidades, una sola vez. | 5 s / 60 s | No aplicable a la app actual. |
| U06 · RF-01/10 | Desde inicio, «Crea una rutina nueva con los cinco ejercicios de la hoja». | La rutina se guarda y al reabrirla hay cinco ejercicios válidos. | 120 s / 240 s | Existe. F01 M02 usó un ejercicio. |
| U07 · RF-04/12 | Desde inicio, «Encuentra Caminata de prueba del día indicado». | Abre el registro correcto y reconoce fecha/categoría. | 15 s / 90 s | Existe. F01 M03 cubrió CRUD, sin tiempo. |
| U08 · RF-08 | Desde inicio, «Encuentra dónde cambiar el tema de la aplicación». | Abre Perfil y ajustes y localiza selector. | 10 s / 60 s | Existe. F01 M08 cubrió perfil y tema. |

Clasificar éxito sin ayuda, éxito con rescate, fallo o abandono. Si una interrupción externa invalida un intento, anotar motivo y mantener el conteo aparte. Los fallos de la app sí cuentan. Registrar ayudas, errores recuperables y errores críticos. Se considera crítico perder registros, sufrir un cierre inesperado o quedar impedido de completar una tarea esencial por un fallo de la app.

## Métricas y SUS

- **Éxito sin ayuda** = éxitos sin asistencia / intentos válidos. Los abandonos válidos cuentan como intentos sin éxito. Reportar numerador, denominador, muestra, tarea y versión. Presentar mediana de éxitos completos sin ayuda. Mostrar fallos, rescates y abandonos por separado.
- **SUS** al final de cada versión. Usar los 10 ítems del Apéndice multimedia 2 de la versión española de Sevilla-González et al., con la misma redacción y orden. Escala 1–5. En los ítems de posición impar, restar 1 a la respuesta. En los ítems de posición par, restar la respuesta de 5. Sumar y multiplicar por 2,5. Reportar 0–100 con el número de cuestionarios completos. Conservar incompletos como tales. [Brooke, escala original](https://hci-studies.org/methods-and-measures/downloads/SUS_Brooke1996.pdf) · [Validación y apéndice en español](https://humanfactors.jmir.org/2020/4/e21161/).
- **Objetivos internos.** ≥90 % de intentos sin ayuda, SUS ≥80 y cero fallos críticos. Una muestra formativa ayuda a priorizar problemas y requiere indicar incertidumbre y sesgos.

## Matriz de accesibilidad y calidad

| Caso | Procedimiento y evidencia | Criterio |
|---|---|---|
| A01 · escalado | 360×800 dp y una pantalla mayor. Claro/oscuro y texto al 100 %, 130 % y 200 %. Abrir destinos principales y Ajustes. | Acciones accesibles mediante desplazamiento. Texto esencial y controles sin cortes que impidan terminar. |
| A02 · contraste | Medir texto sobre superficie real y estados de foco/error/selección por tema. | 4,5:1 texto normal y 3:1 grande. WCAG define grande desde 18 pt o 14 pt en negrita. Texto habitual de unas 16 unidades lógicas se evalúa como normal salvo evidencia de tamaño y peso. |
| A03 · tacto | Medir botones, chips y menús. Probar corrección y borrado sin depender del gesto. | Objetivo móvil ≥48×48 dp, separado de WCAG 2.5.8. Acciones con texto y roles reconocibles. |
| A04 · TalkBack | Recorrer barra, perfil, menú, campos, mensajes y confirmaciones. Enviar valor inválido y volver desde un diálogo. | Orden comprensible, nombres/roles, foco visible y retorno correcto. Estado de guardado y error anunciados. |
| A05 · teclado | Con 360×800 dp, escribir vacío, coma/punto y fuera de rango. Activar IME, desplazar, validar y cancelar. | Guardar alcanzable, foco junto al error, campos preservados y cancelación sin cambio de datos. |
| A06 · gráficos y movimiento | Interpretar período, unidad y datos con TalkBack o lista. Activar reducción de movimiento. | Valores accesibles sin tocar el gráfico. Estados distinguibles por texto o patrón y animaciones secundarias adaptadas. |
| E01 · sensor | F06 en Android físico, caminata conocida. Probar permiso, timeout/ausencia, cambio de día, reinicio y fallback. | Reportar diferencia y condiciones de medición. Identificar origen y verificar que cada incremento se cuenta una vez. |
| E02 · offline | Modo avión, cuatro CRUD y reinicio. | Núcleo operativo y datos persistentes. Una búsqueda opcional fallida queda separada. |
| E03 · integridad | Inyectar por separado fallo de apertura, escritura y recarga. Simular repetición y límite de semana. | Reintento de apertura, una escritura, recarga tras guardado confirmado y conteo en `[inicio, fin)`. |

Fuentes. [Flutter y accesibilidad](https://docs.flutter.dev/ui/accessibility) · [WCAG 2.2](https://www.w3.org/TR/WCAG22/) · [Heurísticas de Nielsen](https://www.nngroup.com/articles/ten-usability-heuristics/) · [Sensores Android](https://developer.android.com/develop/sensors-and-location/sensors/sensors_motion).

## Plantillas vacías

**Sesiones**

| ID anónimo | Franja de edad | Experiencia | Fecha | Versión/orden | Android/API | Ancho/tema/escala | Consentimiento |
|---|---|---|---|---|---|---|---|

**Intentos**

| ID anónimo | Versión | Caso U o A | Duración s | Resultado | Acciones | Rescate | Errores recuperables | Error crítico | Observación |
|---|---|---|---:|---|---:|---|---|---|---|

**SUS**

| ID anónimo | Versión | I1 | I2 | I3 | I4 | I5 | I6 | I7 | I8 | I9 | I10 | Total 0–100 |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|

**Incidencias**

| Pasos | Versión/dispositivo | Caso e ID | Esperado | Observado | Evidencia autorizada | Prioridad/responsable |
|---|---|---|---|---|---|---|

## Pendientes y regresiones por fase

- **F01.** M04 borrado de peso, M05 borrado de agua y M10 cancelación. Retomar con datos ficticios en entorno de prueba. M09 físico pasa a F06. M11 escalado y TalkBack se muestrea en F03 y se repite en F08. Consultar [informe original](PHASE_01_REPORT.md).
- **F03.** A01–A06 y U01/U02/U08. Verificar rutas secundarias, retroceso y posición de lista.
- **F04.** CRUD, cancelación, reinicio, E02/E03 y casos de recarga. Mantener consigna U06/U07 entre versiones.
- **F05.** U04/U05 separados, reloj, pausa, recuperación, guardado único y conservación de histórico.
- **F06.** E01, medianoche asíncrona, agregados por fecha, días únicos y gráficos accesibles.
- **F08.** Repetir accesibilidad, ejecutar estudio y documentar resultados para defensa.
