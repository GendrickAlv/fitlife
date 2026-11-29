# Bocetos de baja fidelidad · FitLife

Propuestas para revisión del equipo. Todos los valores, nombres, fechas y ejemplos son ficticios. Los corchetes representan controles. El orden vertical expresa prioridad y puede ocupar más de una pantalla. Son documentos estáticos. La implementación, las etiquetas de accesibilidad y los tamaños se validarán en Flutter.

## Base común de lectura

Diseñar desde 360×800 dp con áreas seguras del sistema y escala de texto al 100 %, 130 % y 200 %. Usar columna desplazable, títulos con líneas variables, controles de al menos 48×48 dp y botones principales con texto. Al ampliar texto, las filas compactas pasan a una columna, los filtros envuelven o se abren en una hoja y la acción de guardar sigue alcanzable con el teclado activo. Mantener foco, orden visual y lectura con TalkBack. Los bocetos proponen estas propiedades y la [matriz A01–A06](../TEST_PLAN.md) especifica cómo comprobarlas.

## Hoy · RF-03, RF-05, RF-06, RF-08

**Opción 1 · Acción primero**

```text
HOY                         [Perfil y ajustes]
Sábado, 28 de noviembre
[ +250 ml de agua ]      500 ml hoy
[ Registrar peso ]      [ Ver pasos ]
Último peso               72,5 kg · 28 nov
Reto de la semana         2 de 3 sesiones
Actividad reciente        Caminata · 15 min
[ Hoy ] [ Entrenar ] [ Registro ] [ Progreso ]
```

**Opción 2 · Resumen primero**

```text
HOY                         [Perfil y ajustes]
Sábado, 28 de noviembre
Agua 500 ml · Pasos manuales 120 · Reto 2 de 3
[ +250 ml de agua ]      [ Registrar peso ]
[ Hidratación ]          [ Ver pasos ]
Actividad reciente
[ Hoy ] [ Entrenar ] [ Registro ] [ Progreso ]
```

Preferencia para prueba U01/U02: opción 1. Permite pulsar agua antes de leer métricas. Comparar comprensión del resumen con opción 2. A texto ampliado, cada acción ocupa una fila y los datos secundarios pasan debajo. Si no hay registros, mostrar el CTA con “Aún no hay tomas hoy”. Si falla, mantener el último total confirmado y mostrar el error junto a la acción.

## Entrenar · RF-01, RF-09, RF-10

**Opción 1 · Empezar o retomar**

```text
ENTRENAR
[ Entrenamiento libre ]              F05
[ Repetir: Caminata ]                F05
[ Nueva rutina ]   [ Desde plantilla ]
MIS RUTINAS              [ Buscar ]
[ Todas ] [ Favoritas ]
Rutina en casa · 5 ejercicios [ Abrir ]
[ Hoy ] [ Entrenar ] [ Registro ] [ Progreso ]
```

**Opción 2 · Biblioteca propia primero**

```text
ENTRENAR
MIS RUTINAS            [ Nueva rutina ]
[ Buscar ]             [ Favoritas ]
Rutina en casa · 5 ejercicios [ Abrir ]
OTRAS FORMAS DE ENTRENAR
[ Libre ] [ Plantillas ] [ Repetir ]   F05
[ Hoy ] [ Entrenar ] [ Registro ] [ Progreso ]
```

Comparar principiantes y personas con rutina estable. En F03 reservar la jerarquía sin presentar entradas futuras como habilitadas. En F05, si no hay historial, explicar que Repetir requiere una sesión previa y ofrecer Libre. Con texto grande, mostrar accesos de ancho completo y búsqueda antes de filtros.

## Selector y formulario de rutina · RF-01, RF-10

```text
‹ Atrás                    NUEVA RUTINA
[ Desde cero ]             [ Desde plantilla ]
Nombre           [ Rutina de prueba           ]
Categoría        [ Fuerza                     ]
Duración         [ 25 ] min   [ 100 ] kcal est.
EJERCICIOS (1)
Ejercicio de prueba · 3 × 10      [ Editar ]
[ Añadir ejercicio ]   [ Buscar biblioteca ] F05
[ Guardar rutina ]                 [ Cancelar ]
```

Mostrar un campo por fila con teclado y texto ampliado. El selector de ejercicios puede buscar por nombre, filtrar por equipo y ofrecer “Crear ejercicio propio” cuando no haya resultados. Mostrar error junto al campo, enfocar el primer error y conservar lo escrito. Confirmar descarte solo si hay cambios.

## Sesión activa futura · RF-09, RF-10

```text
‹ Entrenar                  SESIÓN EN CURSO · F05
Rutina de prueba                   00:12:40
[ Pausar ]                        [ Finalizar ]
Ejercicio de prueba
Serie 1 · 8 kg × 10 rep            Completada
Serie 2 · [ Carga kg ] [ Repeticiones ]
[ Completar serie ]
Descanso · 00:45                  [ Ajustar ]
[ Añadir ejercicio ]              [ Descartar ]
```

Mostrar también pausa con “Retomar” y un aviso de borrador recuperado. Cuando la unidad sea tiempo o distancia el campo lo dirá. A escala grande las entradas se apilan junto a su valor y la acción de completar está en el flujo de lectura. Si el guardado falla, mantener el cronómetro y los datos del borrador en el estado correspondiente. Confirmar antes de descartar.

## Registro y detalle · RF-02, RF-03, RF-04

```text
REGISTRO                    [ Registrar actividad ]
[ Actividad ] [ Peso ] [ Agua ]
[ Período: 7 días ]          [ Tipo: Todos ]
28 NOV
Caminata · 15 min                   [ Abrir ]
26 NOV
Rutina en casa · 25 min             [ Abrir ]

DETALLE                    ‹ Registro
Caminata · 28 nov, 18:00
15 min · 60 kcal estimadas
[ Editar ] [ Eliminar ]
Eliminado correctamente             [ Deshacer ]
```

A 360 dp los filtros se envuelven, la fecha queda cerca de la fila y Editar y Eliminar aparecen con texto. Si no hay coincidencias, conservar el filtro seleccionado y ofrecer “Limpiar filtros”. Tras volver del detalle, conservar período, tipo y posición.

## Hidratación · RF-03

```text
‹ Hoy                        HIDRATACIÓN
500 ml hoy · Meta personal 2000 ml
[ +150 ml ] [ +250 ml ] [ +330 ml ] [ +500 ml ]
[ Cantidad personalizada ]
18:00 · 250 ml                         [ Opciones ]
16:00 · 250 ml                         [ Opciones ]
Últimos 7 días                         [ Ver lista ]

CANTIDAD PERSONALIZADA
Cantidad [ 250 ] ml        Fecha [ Hoy ] Hora [ 18:00 ]
[ Guardar ] [ Cancelar ]
```

Aumentar espacio entre atajos y usar una columna si las etiquetas crecen. La hoja con teclado mantiene accesible Guardar. La falta de tomas muestra 0 y CTA. Error de fracción junto a cantidad y mensaje de guardado/Deshacer fuera del campo. Editar o borrar una toma recalcula el total.

## Peso · RF-02, RF-05

```text
‹ Registro                 PESO
Última medición       72,5 kg · 28 nov
Cambio en el período  +0,5 kg · 2 días medidos
[ 7 días ] [ 30 días ]               [ Ver lista ]
[ Registrar peso ]
28 nov    72,5 kg                    [ Opciones ]
25 nov    72,0 kg                    [ Opciones ]

REGISTRAR PESO
Fecha [ Hoy ]   Peso [ 72,5 ] kg
Nota opcional [                            ]
[ Guardar ] [ Cancelar ]
```

Una medición se presenta con su fecha y la indicación “Aún no hay datos para ver una tendencia”. Los días sin datos quedan reconocibles. A escala grande, dato y fecha en líneas separadas. Si se conserva IMC, dejar su explicación disponible en texto.

## Progreso y retos · RF-05, RF-07

```text
PROGRESO     [ Actividad ] [ Peso ] [ Agua ] [ Pasos ]
[ 7 días ] [ 30 días ]
7 DÍAS · 2 sesiones · 40 min
[ Gráfico de minutos: fechas y unidad ]
[ Ver valores por fecha ]
RETOS SEMANALES
2 de 3 sesiones · lunes a domingo     [ Abrir reto ]
[ Nuevo reto ]
```

Los controles de período preceden al gráfico y los datos se presentan también como lista. Texto ampliado: indicadores en columna, segmentos adaptables y resumen antes del gráfico. Un reto puede indicar “Sin actividad esta semana” y “0 de 3 sesiones”. Abrir permite editar o eliminar con confirmación.

## Perfil y ajustes · RF-08, RF-12

```text
‹ Hoy                         PERFIL Y AJUSTES
Perfil local
Nombre [ Persona de prueba                 ]
Metas [ Agua ] [ Pasos ] [ Sesiones ] [ Peso opcional ]
[ Guardar perfil ]
Tema [ Sistema ] [ Claro ] [ Oscuro ]
[ Sensor de pasos ]     [ Acerca de FitLife ]
```

A 200 %, agrupar por encabezados y usar opciones de tema verticales cuando sea necesario. Poner estado seleccionado junto a la etiqueta y mantener Acerca de y Sensor visibles con desplazamiento. Ajustes presenta las metas como preferencias personales.

## Sensor de pasos · RF-06

```text
‹ Hoy                     SENSOR DE PASOS
120 pasos · registro manual
Fuente automática · no disponible
[ Agregar pasos ]        [ Cómo se cuentan ]
[ Iniciar conteo ]       cuando el sensor esté disponible

AGREGAR PASOS
Cantidad [ 120 ] pasos
[ Guardar ] [ Cancelar ]
```

Si está disponible, mostrar fuente y estado con “Detener conteo”. Tras denegar permiso, emplear mensaje claro y conservar entrada manual. A escala grande, separar conteo, fuente y controles. Explicar que distancia y kcal, si se muestran, son estimaciones. La caminata F06 valida comportamiento.

## Vacío, carga, error y guardado · RNF-01, RNF-04

```text
SIN REGISTROS           CARGANDO
Aún no hay tomas.        Cargando tomas…
[ Registrar agua ]       [ Volver ]

SIN COINCIDENCIAS       ERROR DE LECTURA
No hay datos de hoy.     No se pudieron cargar las tomas.
[ Limpiar filtros ]      [ Reintentar carga ]

GUARDANDO               GUARDADO CON VISTA PENDIENTE
Registrando…             La toma se guardó.
[ Guardar desactivado ]  [ Actualizar lista ]
```

El último mensaje corresponde a escritura confirmada con recarga fallida. Para fallo de escritura, mostrar “No se pudo guardar”, conservar el formulario y ofrecer reintentar la escritura. Los mensajes se anuncian con texto. Verificar foco, lectura y salida con teclado. Al ampliar, botones de ancho completo y jerarquía de lectura continua.

## Direcciones visuales para comparar

Las tres usan roles semánticos de fondo, texto, acción, aviso y foco. Foco y aviso siempre incluyen borde perceptible, estado o mensaje. La tipografía del sistema Android sirve de referencia offline. Las familias externas, sus licencias, archivos, fuentes de reserva y tamaños finales quedan para F03. El contraste listado corresponde a texto sobre una superficie sólida. Los estados de controles, transparencias, foco y gráficos deben medirse en la implementación.

| Dirección | Paleta por roles | Jerarquía y componentes | Riesgo y modo oscuro |
|---|---|---|---|
| **A · Bienestar editorial** | Marfil `#FAF7EE`, texto bosque `#24382F`, acción `#205344` con blanco, aviso cálido `#873D28`. | Título de peso fuerte, cifra tabular y cuerpo alrededor de 16 unidades lógicas. Lista con separaciones y una acción principal sólida. | Contraste alto en pares de muestra. En oscuro fondo `#14231E`, texto `#E7F0E7`, acción menta `#A9D2BD` con texto `#16372D`. Coste medio de ajustar roles en ambos modos. |
| **B · Rendimiento deportivo** | Fondo `#F4F2ED`, texto grafito `#20252D`, acción/aviso óxido `#963D20` con blanco en acción. | Números grandes y compactos, encabezados firmes, indicador con unidades bajo cifra y botones amplios. | El acento debe reservarse para evitar urgencia en métricas de salud. Oscuro sobre `#20252D`, texto `#F3F2F0`, acción `#F3AC82` con `#302015`. Coste medio. |
| **C · Funcional** | Fondo `#F6F9FC`, texto `#243546`, acción/énfasis `#245679` con blanco en acción. | Jerarquía tipográfica sencilla y espaciado amplio. Filas claras y controles con contorno donde se necesite distinguir una acción. | Menor complejidad temática y menor identidad diferenciada. Oscuro `#152330`, texto `#E9F0F6`, acción `#ABD4F2` con `#153550`. |

### Tres ejemplos de Hoy con los mismos datos ficticios

```text
A · BIENESTAR EDITORIAL
Hoy / sábado 28
[ +250 ml de agua ]             500 ml hoy
Última medición · 72,5 kg
[ Ver pasos ]             [ Perfil y ajustes ]

B · RENDIMIENTO DEPORTIVO
HOY                             [ Perfil y ajustes ]
500 ml HOY      2 DE 3 SESIONES
[ +250 ml de agua ]             [ Ver actividad ]
Peso · 72,5 kg                  [ Registrar peso ]

C · FUNCIONAL
Hoy                             [ Perfil y ajustes ]
Agua · 500 ml hoy               [ +250 ml ]
Peso · 72,5 kg                  [ Registrar peso ]
Pasos · 120 manuales            [ Ver pasos ]
```

### Contraste calculado

Se linealizó cada canal sRGB normalizado con umbral 0,04045 y se calculó luminancia relativa mediante 0,2126 R + 0,7152 G + 0,0722 B. La razón es (L más clara + 0,05) / (L más oscura + 0,05), redondeada aquí a dos decimales. Texto normal requiere ≥4,5:1 y texto grande ≥3:1 según la definición de WCAG. Los ratios siguientes verifican pares propuestos para texto. [WCAG 2.2](https://www.w3.org/TR/WCAG22/#contrast-minimum).

| Dirección | Texto/fondo claro | Texto/acción clara | Aviso/fondo claro | Texto/fondo oscuro | Texto/acción oscura |
|---|---:|---:|---:|---:|---:|
| A | 11,66:1 | 8,82:1 | 7,19:1 | 13,98:1 | 7,81:1 |
| B | 13,76:1 | 7,03:1 | 6,29:1 | 13,76:1 | 8,22:1 |
| C | 11,88:1 | 7,83:1 | 7,41:1 | 13,89:1 | 8,11:1 |

**Recomendación para comparar en F03.** Probar A con la jerarquía Hoy opción 1 y cifras de lectura rápida. Mantener C como referencia de simplicidad y B como referencia de énfasis de actividad. El equipo decide después de contrastar acceso a agua, Ajustes, lectura ampliada y modo oscuro con [el protocolo](../TEST_PLAN.md).
