# Hoy · comportamiento de Fase 03

Hoy abre en la fecha local y selecciona Hidratación. Conserva la fecha, el modo y la posición al visitar otras pestañas. El encabezado presenta el wordmark adecuado al tema y el acceso Perfil y ajustes. El saludo usa un nombre personalizado si existe. Las preferencias guardadas conservan su valor histórico.

## Calendario y registro

- La semana de la fecha elegida se genera de lunes a domingo con las iniciales L M W J V S D y los números reales. El control anuncia la fecha completa en español, el estado de actividad y la selección. Una o más sesiones vuelven verde el día. El borde permanece ligado a la selección y el subrayado a hoy.
- Se puede tocar una fecha de la semana o elegir una fecha desde 2000 hasta hoy en el calendario. Los días futuros quedan deshabilitados. Volver a hoy conserva el modo. Al cruzar la medianoche o reanudar la app, el panel ajusta la definición de hoy y conserva cualquier fecha histórica válida.
- Consultar días o modos ejercita lecturas locales. Los formularios de peso, actividad y agua heredan la fecha seleccionada y permiten revisarla antes de guardar. Si se consulta un día anterior, el atajo de agua ofrece una toma con fecha explícita. El botón del sensor se etiqueta Ver sensor de hoy.

## Las cuatro métricas

| Modo | Fuente y estado visible | Acción contextual |
|---|---|---|
| Hidratación | Suma diaria de `HydrationProvider` y meta diaria actual, si es válida. El agua recorta el relleno azul desde abajo hasta 0–100 %. El texto conserva la cantidad cuando supera la meta. | +250 ml para hoy, otra cantidad y Ver agua. |
| Peso | Última medición válida hasta el fin de la fecha seleccionada, con fecha y meta opcional. «Sin registro» cuando todavía no hay una medición para ese corte. La silueta mantiene su geometría fija y el color pizarra. | Registrar peso y Ver peso. |
| Pasos | `StepProvider.stepsInRange` consulta el día elegido. Para hoy incorpora el valor en vivo sin sumar nuevamente la fila de ese mismo día. El acento se recorta a la parte inferior de la silueta. | Ver pasos o Ver sensor de hoy. |
| Entrenamiento | `ActivityProvider.activitiesInWeek` recibe el lunes de la fecha elegida. Las cifras cuentan sesiones, incluso si hay más de una en la misma fecha, frente a la meta semanal. El cuerpo mantiene una zona de actividad genérica. | Ver rutinas abre Entrenar. Registrar actividad está disponible en todos los modos. |

Las metas de hidratación, pasos y sesiones se toman del perfil actual. Al revisar el pasado, el texto avisa que se trata de la meta actual. Si la meta falta, es inválida o el perfil no se pudo cargar, se presenta el valor disponible sin fracción. Un fallo de la fuente se anuncia con Recargar. La pantalla puede mantener la última lectura disponible hasta recargar.

## Guardado rápido

El botón +250 ml queda deshabilitado mientras se procesa una toma. El guardado confirmado actualiza el selector y muestra una confirmación. Si la escritura o la lectura posterior fallan, aparece un aviso y se pide recargar y revisar el registro antes de volver a guardar. Recargar consulta los datos sin repetir la toma. La distinción entre los dos tipos de fallo queda registrada en D-10. [Decisiones](../DECISIONS.md)

## Composición y acceso

La maqueta del equipo da la composición del encabezado, la semana, el centro y las cuatro pestañas. La implementación expande el selector activo en su propia fila. A 320 dp o con texto ampliado, conserva cuatro objetivos táctiles y desplaza el valor activo a una franja debajo. Cada icono dispone de etiqueta en la semántica y de tooltip. La silueta se dibuja con un `CustomPainter` y se excluye de la semántica para que el valor se lea una vez en el selector. La animación de las anchuras comparte el espacio disponible al ajustar la ventana. [Maqueta aprobada](references/HOME_APPROVED.png) · [Sistema de diseño](../DESIGN_SYSTEM.md)

**Consejo del día** aparece de forma compacta debajo del saludo y la fecha, antes del calendario semanal (`WeekStrip`). El título abre el detalle completo del consejo y **Ver todos** abre el catálogo de Bienestar como pantalla secundaria, con objetivos táctiles independientes. Ambos usan el día local del dispositivo al abrirse, incluso si el calendario de Hoy muestra una fecha anterior. Las fichas se cargan del catálogo incluido en la app. [Informe F06](../workstreams/F06_WELLNESS_REPORT.md#6-integración-en-hoy)
