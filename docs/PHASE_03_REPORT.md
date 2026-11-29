# FitLife · Informe de Fase 03

29 de noviembre de 2026. La fase se trabajó dentro del directorio principal `fitlife`, en `feature/phase-03-ui-redesign`. La revisión de código verificada fue `c49e424f2140d87a9a3b938942cc88420f5fb3bd`, a partir de `104bb33`, con F01 y F02 ya integradas en la rama local `main`. La entrega se integra en `main` por autorización expresa del usuario. La revisión visual y de uso por el equipo sigue pendiente. [Encargo](FASE_03_CODEX.md)

## Resultado y decisiones

- La app usa el logo oficial en claro y oscuro, el símbolo en Acerca de y el ícono propio en Android. El APK contiene los catorce PNG originales. Los cinco recursos clásicos de launcher derivan del ícono oficial. El recurso adaptativo usa la capa transparente centrada sobre verde bosque.
- La barra inferior mantiene Hoy, Entrenar, Registro y Progreso. Las cinco rutas secundarias y Acerca de tienen accesos identificables. Se retiró el antiguo menú Más tras comprobar las rutas y el retorno. D-03 y D-04 registran la navegación y los roles visuales aplicados para revisión.
- Hoy combina calendario local, valores obtenidos de los providers y acciones contextuales. La revisión detectó y corrigió el cálculo de sesiones cuando el día elegido cae después del lunes. También se corrigió la expansión del selector al pasar de una fila ancha a texto ampliado.
- Se conserva SQLite v1, los modelos, los repositorios, los siete providers, SharedPreferences y el lock de dependencias. Los tres archivos de registro de plugins de Windows con cambios previos se verificaron byte por byte y quedaron fuera de los commits.
- La maqueta aprobada y la vista previa de la marca se guardaron como referencias de documentación. El montaje Canva se consultó desde el ZIP para inspiración y queda en ese material de referencia. La hoja de ruta maestra sigue en la copia externa `FITLIFE_ROADMAP.md` compartida por el equipo. [Referencias de diseño](ux/references/) · [Decisiones](DECISIONS.md)

## Implementación por pantalla

| Pantalla | Estado | Verificación en Flutter | Entrada y cambios |
|---|---|---|---|
| Hoy | IMPLEMENTADA | PASS | `lib/screens/dashboard/`. Cuatro métricas, selección por fecha, acciones contextuales y atajo de 250 ml protegido contra doble pulsación. |
| Entrenar | IMPLEMENTADA | PASS | `lib/screens/routines/`. Lista, búsqueda, favoritas, filtros, detalle, formulario y hoja de ejercicios. |
| Registro | IMPLEMENTADA | PASS | `lib/screens/history/`. Actividades agrupadas, período, categoría, editar, eliminar y Deshacer. Enlaces Agua y Peso. |
| Hidratación | IMPLEMENTADA | PASS | `/hydration`. Atajos, lista diaria e histórica, fecha y hora, recarga, edición y lectura de valores. |
| Peso | IMPLEMENTADA | PASS | `/weight`. Resumen neutral y unidades, meta opcional, nota, historial, gráfico y formulario existentes. |
| Progreso | IMPLEMENTADA | PASS | `lib/screens/stats/`. Actividad, Peso e Hidratación a 7 o 30 días y desglose textual de cada agregado. |
| Retos | IMPLEMENTADA | PASS | `/challenges`. Cifras derivadas y secciones de semana actual, futuras y anteriores. Un reto del lunes con hora se sigue agrupando en su semana. |
| Sensor de pasos | IMPLEMENTADA | PASS con sensor de prueba | `/steps`. Estado, meta, registro manual, historial, distancia y calorías estimadas. |
| Perfil y ajustes | IMPLEMENTADA | PASS | `/settings`. Perfil local, metas, tema persistido y rutas a Sensor y Acerca de. |

En la tabla, PASS se refiere a las comprobaciones automatizadas de cada módulo. La validación Android en teléfono figura en los pendientes. [Navegación](USER_FLOWS.md) · [Sistema de diseño](DESIGN_SYSTEM.md) · [Especificación de Hoy](ux/HOME_INTERACTION_SPEC.md)

## Verificación

Flutter 3.50.1 y Dart 3.14.0 en Windows. Se utilizó `FLUTTER_WINDOWS=false` en los procesos de CLI para esta verificación de Android, Web y pruebas.

| Comprobación | Resultado |
|---|---|
| `flutter pub get --enforce-lockfile` | PASS, salida 0. El lock se conservó. |
| Suite de entrada desde `104bb33` | 68 de 68, salida 0. |
| `dart format` aplicado a Dart editado | PASS, salida 0. |
| `flutter analyze --no-pub` | PASS, salida 0, sin incidencias. |
| `flutter test --no-pub --reporter expanded` | PASS, salida 0, 81 de 81. Trece casos adicionales. |
| Render de escenarios con SQLite ficticio | PASS, salida 0. Se guardaron y revisaron 21 PNG. |
| `flutter build apk --debug --no-pub` | PASS, salida 0. `build/app/outputs/flutter-apk/app-debug.apk`, 170.619.322 bytes. SHA-256 `5fbc44eacc03abf17ab04e799ed783d7aead48593e37fcc04ba490b138b175ef`. |
| `flutter build web --no-pub` | PASS, salida 0. Salida en `build/web`. |
| Arranque y recorrido en Android | NO EJECUTADO. ADB reportó cero dispositivos y el emulador se mantuvo apagado. |

Las pruebas cubren navegación, retorno y filtros, calendario que cruza de mes, fechas futuras, cambio de día al reanudar, apertura histórica de formularios, conteo de sesiones, suma de pasos, valores de gráfica, guardado rápido único y fallo tras la escritura. Se ejercitaron los cuatro destinos, rutas secundarias y formularios a 360 dp con texto al 100 % y 130 %, a 320 dp al 200 % en ambos temas y a 600 dp al 200 % en oscuro. Hoy pasó las pautas de Flutter para nombre accesible y objetivo táctil Android con texto al 200 %. [Prueba de Hoy](../test/dashboard_screen_test.dart) · [Prueba de rutas](../test/widget_test.dart)

Se corrigieron mensajes cortados en los campos de duración y calorías a 360 dp. La captura de validación usa un inset de teclado simulado. El contraste de pares opacos se calculó para claro y oscuro. Las capturas muestran la implementación renderizada, con Roboto e iconos de Material cargados desde el SDK. [Capturas](screenshots/phase03/) · [Contraste](DESIGN_SYSTEM.md#contraste-calculado)

## Pendientes y fases siguientes

- Para A04 y A05 quedan TalkBack, foco, retorno e IME reales. A01, A02, A03 y A06 cuentan con comprobaciones automatizadas o mediciones parciales. La revisión del contraste en todos los estados, la máscara del launcher y el comportamiento físico quedan para un teléfono. El arranque, persistencia tras cerrar el proceso y uso sin conexión se deben ejecutar en Android. M04, M05, M10 y M11 conservan los pendientes de su matriz. Web quedó verificada a nivel de compilación.
- La previsualización usa datos ficticios. Los tiempos, éxito sin ayuda, SUS y revisión con participantes requieren el protocolo del equipo.
- En F04 queda D-10, que distingue un fallo de escritura del fallo de recarga posterior. El atajo de Hoy pide comprobar el registro y permite recargar antes de repetir la acción. El Deshacer de eliminar se conserva en los módulos existentes.
- En F05 quedan la sesión activa y su biblioteca avanzada. En F06 quedan el conteo en dispositivo físico (M09), deduplicación y concurrencia de sensores y nuevas métricas. La evaluación nutricional se conserva según la hoja de ruta. [Plan de pruebas](TEST_PLAN.md) · [Decisiones](DECISIONS.md)

## Reproducción y reversión

Desde la raíz, resuelve el lock, ejecuta el análisis y las 81 pruebas y compila el APK con los comandos de la tabla. Abre Hoy con un conjunto ficticio, cambia los cuatro selectores, consulta una fecha anterior, regresa a hoy y registra agua. Recorre las cuatro pestañas, cambia el tema en Perfil y ajustes y prueba el retroceso desde cada ruta. Los datos sugeridos para reproducir las vistas están en el índice de capturas. [Índice de capturas](screenshots/phase03/)

Para revertir F03 desde `main`, identifica este commit documental con `git log -- docs/PHASE_03_REPORT.md` y aplícale `git revert`. Después ejecuta `git revert c49e424` para revertir el código. Git conserva los commits de las fases previas y cualquier trabajo posterior, resolviendo conflictos si corresponde. Los registros locales se conservan porque el esquema y el identificador de la app siguen vigentes.
