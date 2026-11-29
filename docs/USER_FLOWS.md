# Arquitectura de información y flujos · FitLife

Fase 03 implementa cuatro destinos. Los flujos de sesión activa continúan previstos para F05. [Requisitos](REQUIREMENTS.md) · [Bocetos de F02](ux/WIREFRAMES.md) · [Tareas](TEST_PLAN.md)

## Mapa implementado en Fase 03

| Origen | Destinos |
|---|---|
| Hoy | Perfil y ajustes, registrar actividad para la fecha seleccionada, atajos de agua y peso, sensor, rutinas y retos |
| Entrenar | Buscar, filtrar y marcar favoritas. Abrir detalle, formulario de rutina y registro de entrenamiento |
| Registro | Actividad filtrable, formulario de actividad, Peso e Hidratación |
| Progreso | Gráficas de Actividad, Peso e Hidratación, Retos y Sensor de pasos |
| Perfil y ajustes | Tema, metas, Sensor de pasos y Acerca de |

El navegador conserva filtros, fecha y modo al volver a una pestaña. El retroceso de una pantalla secundaria devuelve al punto de entrada. [Comportamiento de Hoy](ux/HOME_INTERACTION_SPEC.md) · [Contrato y rutas](CONTRACT.md)

## Mapa histórico al inicio de F02 (`c4dd9aa`)

```mermaid
flowchart TD
    Root["HomeShell · IndexedStack"] --> Inicio["Inicio"]
    Root --> Rutinas["Rutinas"]
    Root --> Historial["Historial"]
    Root --> Progreso["Progreso"]
    Root --> Mas["Más"]
    Mas --> Peso["/weight · Peso"]
    Mas --> Agua["/hydration · Hidratación"]
    Mas --> Retos["/challenges · Desafíos"]
    Mas --> Pasos["/steps · Sensor de pasos"]
    Mas --> Ajustes["/settings · Perfil y ajustes"]
    Mas --> Acerca["Acerca de · diálogo"]
    Ajustes --> Acerca
    Inicio -.-> Agua
    Inicio -.-> Peso
    Inicio -.-> Pasos
    Inicio -.-> Ajustes
    Rutinas --> Detalle["Detalle y formulario de rutina"]
    Detalle --> FormAct["Formulario de actividad"]
    Inicio --> FormAct
    Historial --> FormAct
    Progreso --> Series["Actividad · Peso · Hidratación"]
```

Las líneas discontinuas representan pantallas abiertas con `MaterialPageRoute` desde Inicio. Las rutas nombradas se registran en [AppRoutes](../lib/core/routes.dart) y el orden de pestañas en [HomeShell](../lib/screens/shell/home_shell.dart). Acerca de se abre con `showAboutDialog`.

## Mapa candidato documentado en F02

```mermaid
flowchart TD
    Root["Cuatro pestañas con texto"] --> Hoy["Hoy"]
    Root --> Entrenar["Entrenar"]
    Root --> Registro["Registro"]
    Root --> Progreso["Progreso"]
    Hoy --> Perfil["Perfil y ajustes · acceso con texto"]
    Hoy --> Rapido["Agua +250 ml · Registrar peso · Pasos"]
    Hoy --> Retos["Retos semanales"]
    Entrenar --> Rutinas["Mis rutinas · favoritas · detalle"]
    Entrenar --> Opciones["Libre · plantilla · repetir · biblioteca, F05"]
    Registro --> Filtros["Actividad · Peso · Agua, F04"]
    Registro --> Manual["Registrar actividad manual"]
    Progreso --> Metricas["Actividad · Peso · Hidratación · pasos"]
    Progreso --> Retos
    Perfil --> Acerca["Acerca de"]
    Perfil --> Pasos["Sensor y opción manual"]
    Rapido --> Pasos
```

| Alternativa | Ventaja | Coste y forma de validarla |
|---|---|---|
| Cinco pestañas actuales | Etiquetas familiares y un directorio único en Más. | Las acciones clave compiten con dos niveles de navegación. Sirve como referencia para U01, U02 y U08. |
| Cuatro destinos propuestos | Registro concentra consulta y correcciones. Hoy muestra acciones y Entrenar prepara reutilización. | Puede ocultar ajustes, sensor o retos. Mostrar Perfil y ajustes con texto, duplicar entradas sin duplicar el dato y comprobar que personas con distintas preferencias de lectura encuentren cada destino. |

### Trazabilidad de rutas y acciones

| Pantalla o acción actual | Entrada actual comprobada en código | Destino propuesto y vía de acceso | Fase |
|---|---|---|---|
| Inicio `DashboardScreen` | Pestaña Inicio. Saludo, resumen, actualización, atajos, retos y actividad reciente | Hoy. Conservar actualización y resumen. Dar prioridad a acciones frecuentes con texto. | F03 |
| Rutinas `RoutinesScreen` | Pestaña Rutinas. Búsqueda, categorías, Favoritas y Nueva rutina | Entrenar → Mis rutinas. Mantener búsqueda y Favoritas visibles. | F03/F04 |
| `RoutineDetailScreen`, `RoutineFormScreen`, `ExerciseSheet` | Lista → detalle o formulario por constructor. Detalle → editar, favorito, borrar. Formulario → hoja de ejercicio | Entrenar → Mis rutinas → detalle, Crear o Editar → Añadir ejercicio. Mantener confirmación y relación histórica. | F04 |
| Registro desde rutina `ActivityFormScreen` | Detalle de rutina → Registrar entrenamiento | Detalle → Registrar entrenamiento realizado. Crear caso futuro aparte para Iniciar sesión. | F04/F05 |
| Historial `HistoryScreen` | Pestaña Historial. Semana/Mes/Todo, categoría, tap para editar y gesto para borrar | Registro → Actividad. Añadir filtros explícitos, acceso a detalle con Editar/Eliminar y opción Deshacer. | F03/F04 |
| Alta/edición de actividad `ActivityFormScreen` | Historial, Inicio o detalle de rutina mediante constructor | Registro → Registrar actividad manual. Atajo opcional desde Hoy y conservación del acceso desde rutina. | F04 |
| Progreso `StatsScreen` | Pestaña Progreso con Actividad/Peso/Hidratación, 7/30 días | Progreso → mismos indicadores con resumen/lista y enlace a Desafíos. | F03/F06 |
| Más `MoreScreen` | Pestaña con seis accesos | Entradas explícitas repartidas. Hoy → Peso, Hidratación, Sensor, Desafíos y Perfil. Progreso → Desafíos. Perfil → Sensor y Acerca de. | F03 |
| `/weight` y `WeightFormScreen` | Más nombrada. Inicio abre Peso por constructor. Peso → alta/edición/borrado | Hoy → Registrar peso. Registro → Peso y Progreso → Peso → lista/medición. Mantener ruta nombrada y menú de corrección. | F03/F04/F06 |
| `/hydration` y `WaterFormSheet` | Más nombrada. Inicio abre Hidratación desde el resumen y registra +250 ml directo. Cantidades rápidas/edición/borrado en Hidratación | Hoy → +250 ml o Hidratación. Registro → Agua → Personalizado/Editar/Eliminar. Conservar acceso al gráfico. | F03/F04 |
| `/challenges` y `ChallengeFormScreen` | Más nombrada o Inicio por constructor. Sugerencias, crear, editar y borrar | Progreso → Desafíos semanales y Hoy → reto de la semana. Mantener rutas y comparabilidad histórica. | F03/F06 |
| `/steps` y modo manual | Más nombrada. Atajo y resumen desde Inicio. Sensor ofrece iniciar/detener y Agregar pasos | Hoy → Pasos y Perfil → Sensor de pasos. Mantener inicio/parada y opción manual. | F03/F06 |
| `/settings` | Más y botón de Inicio. Perfil local, metas y tema | “Perfil y ajustes” en encabezado con texto y foco, desde Hoy. Conservar ruta. | F03/F04 |
| Acerca de | Más y Ajustes abren diálogo sin ruta nombrada | Perfil y ajustes → Datos → Acerca de. | F03 |

## Registro rápido y manejo de fallos

```mermaid
flowchart LR
    Hoy["Hoy"] --> Tipo{"¿Agua rápida, personalizada o peso?"}
    Tipo -->|Agua rápida| Pendiente["Registrar una vez · estado Guardando"]
    Tipo -->|Personalizada o peso| Form["Formulario · fecha, valor y unidad"]
    Form -->|Cancelar| Vuelta["Volver al origen"]
    Form -->|Guardar| Valido{"¿Entrada válida?"}
    Valido -->|No| Form
    Valido -->|Sí| Pendiente
    Pendiente --> Escritura{"¿Escritura confirmada?"}
    Escritura -->|"No confirmada"| Error["Mostrar error y conservar datos"]
    Error -->|"Reintentar después de resolver"| Pendiente
    Escritura -->|Sí| Recarga{"¿Lista actualizada?"}
    Recarga -->|Sí| Exito["Mostrar total y opción Deshacer cuando aplique"]
    Recarga -->|No| SoloCarga["Indicar guardado y ofrecer recargar"]
    SoloCarga --> Recarga
```

## Sesión futura · F05

```mermaid
flowchart TD
    Entrar["Entrenar"] --> Origen{"¿Libre, rutina, plantilla o repetir?"}
    Origen --> Seleccion["Preparar borrador editable"]
    Seleccion --> Activa["Sesión activa · cronómetro y ejercicios"]
    Activa --> Serie["Registrar serie y descanso editable"]
    Serie --> Activa
    Activa --> Pausa["Pausar · mantener lo realizado"]
    Pausa -->|Retomar| Activa
    Activa -->|Cerrar app| Recuperar["Ofrecer recuperar borrador"]
    Recuperar --> Activa
    Activa --> Salir{"¿Finalizar o descartar?"}
    Salir -->|Descartar confirmado| Cerrar["Eliminar solo el borrador"]
    Salir -->|Volver| Activa
    Salir -->|Finalizar| Validar{"¿Datos válidos y guardado confirmado?"}
    Validar -->|No| Activa
    Validar -->|Sí| Historial["Una sesión en Registro"]
```

## Recorridos y estados alternativos

La estimación cuenta pulsaciones de navegación o confirmación desde la pantalla indicada. Los campos escritos, esperas, desplazamientos y diálogos del sistema se registran por separado. Los rangos son hipótesis del boceto.

| Flujo y entrada | Precondición, recorrido y resultado | Vacío, error, cancelación y retroceso | Acciones estimadas y éxito |
|---|---|---|---|
| FL-01 Agua rápida · Hoy | Con Hoy visible, pulsar +250 ml. Mostrar “Guardando” y luego actualizar total en el mismo lugar. Deshacer revierte esa toma. | Sin tomas mostrar 0 ml y un atajo. Fallo sin escritura permite reintentar. Si el guardado ocurrió, ofrecer recargar. Volver conserva lo confirmado. | 1 para añadir y 1 opcional para deshacer. Total y fila aumentan una sola vez. U01. |
| FL-02 Agua personalizada · Hoy o Registro | Abrir Hidratación/Agua → Personalizado, escribir entero entre 50 y 5000 ml y fecha → Guardar. Para corregir, seleccionar toma → Editar o Eliminar. | Teclado y error junto al campo. Fracciones/no finitos no escriben. Cancelar o volver tras dar opción de descartar si hubo cambios. Borrado confirmado con Deshacer donde aplique. | 2–3 para alta sin tecleo. 3–4 para corregir. Total/fecha se actualizan. RF-03. |
| FL-03 Peso · Hoy, Registro o Progreso | Registrar peso, elegir fecha, escribir kg y nota opcional, guardar. En lista, abrir medición → Editar o Eliminar. En Progreso, elegir período y consultar resumen/fechas. | Vacío con CTA; con un día mostrar valor sin inferir tendencia. Mantener texto al fallar. Cancelar deja datos intactos. Confirmar eliminación. | 2 para alta desde Hoy. 3–4 para editar/borrar. 2–3 para tendencia. U02/U03. |
| FL-04 Rutina · Entrenar | Abrir Nueva rutina → Desde plantilla o Desde cero. Elegir ejercicios de catálogo local (F05) o propios, ajustar y guardar. Favoritas permite volver a una rutina. Desde el detalle se mantiene el registro retrospectivo. | Sin rutinas, acción para crear o explorar plantilla. Sin resultado, ajustar filtros/crear ejercicio. Mostrar carga/error. Atrás solicita descartar cambios si existen. Borrar mantiene historial. | 3 de preparación + al menos 2 por ejercicio y 1 de guardado. U06 exige persistencia con cinco ejercicios. |
| FL-05 Actividad manual e historial · Registro | Abrir Registrar actividad, ingresar datos válidos, guardar. Abrir filtros de fecha/tipo, aplicar y elegir fila. Detalle ofrece Editar/Eliminar, con Deshacer para borrado. | Diferenciar sin historial, sin coincidencias y fallo de carga. Limpiar filtro restaura lista. Cancelar formulario conserva historial. | 2 alta y 3–5 consulta filtrada. U07 localiza registro exacto. |
| FL-06 Sesión · Entrenar (F05) | Elegir Libre, rutina, plantilla o Repetir. Con borrador preparado, iniciar → registrar series → ajustar descanso → pausar/retomar cuando haga falta → finalizar → confirmar. | Sin historial, Repetir conserva una explicación y ofrece Libre. Si error de guardado, conservar borrador. Si se sale, ofrecer conservar o descartar. Tras reinicio, recuperar. | 1–3 para empezar y 1–3 por serie. U04/U05. Una sesión final y borrador consistente. |
| FL-07 Sensor · Hoy o Perfil | Abrir Pasos → iniciar conteo, solicitar permiso si aplica. Mostrar fuente, continuar/detener. Para alternativa Agregar pasos → introducir entero → guardar. | Denegado/sin sensor/timeout ofrece manual sin repetir permiso. Cancelar entrada no suma pasos. Si falla guardar, informar qué dato se conserva. | 2 para iniciar, permiso aparte. 3–4 para ingreso manual. RF-06, M09 físico. |
| FL-08 Retos · Hoy o Progreso | Abrir desafíos → Nuevo reto o sugerencia → definir tipo, meta y semana → guardar. Abrir reto para editar o eliminar. | Con cero, mostrar unidad y forma de empezar. Meta inválida conserva formulario. Cancelar conserva resultado anterior. El borrado confirma. | 3–4 alta/edición, 2–3 ver progreso. RF-07, M06. |
| FL-09 Perfil y tema · Hoy | Abrir Perfil y ajustes con texto. Cambiar nombre/meta y guardar. Elegir Claro, Oscuro o Sistema y comprueba selección. Acceder a Acerca de desde Datos. | Si falla guardar, dejar edición visible. Retroceso vuelve a la pestaña de origen. Validar descubrimiento con texto ampliado. | 1 para abrir, 2 para tema desde Hoy, 2–3 para Acerca de. U08. |

En F03 se propone desarrollar navegación, encabezados y componentes reutilizables. El CRUD, las series, el contador y la fuente de gráficos conservan su alcance por fase según [Decisiones](DECISIONS.md).
