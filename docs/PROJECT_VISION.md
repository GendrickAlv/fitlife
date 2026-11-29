# Visión de producto · FitLife

Propuesta para revisión del Equipo 4 · 28 de noviembre de 2026

## Problema y propuesta de valor

Anotar una sesión, un vaso de agua o una medición de peso compite con la actividad que se está realizando. Cada dato debe poder registrarse sin completar información ajena a la tarea. FitLife propone reunir el registro diario y su consulta en una app Android en español, con almacenamiento local y acciones legibles. El equipo podrá demostrar de dónde sale un valor, cómo se guarda y cómo se corrige en la interfaz.

## Perfiles hipotéticos

| Perfil | Contexto y necesidad | Tarea y condición de éxito |
|---|---|---|
| Persona que empieza a registrar hábitos | En casa o después de caminar. Poco tiempo y vocabulario de entrenamiento limitado. Puede omitir metas. | Registra agua o peso desde una acción con texto. Encuentra el registro y entiende sus unidades. |
| Persona con experiencia de entrenamiento | Gimnasio, atención intermitente y posible falta de red. Alterna entre rutinas y sesiones espontáneas. | Selecciona una rutina, repite una sesión o empieza libremente. En F05 puede pausar, completar series y recuperar el borrador. |
| Persona mayor que prefiere lectura cómoda | En casa o caminando. El tamaño del texto y la facilidad para encontrar ajustes pueden variar. | Identifica las acciones por sus etiquetas, consulta una evolución en texto y puede usar pasos manuales sin asistencia. |

Estos perfiles son hipótesis para reclutar y probar tareas. El estudio [propuesto](TEST_PLAN.md) todavía no se ha ejecutado.

## Alcance y objetivos

- **Núcleo académico.** Rutinas, peso, hidratación e historial con CRUD, validación, SQLite, navegación y gestión de estado. Priorizar acceso al registro y recuperación de errores. F03 ajusta arquitectura visual y navegación. F04 mejora los módulos.
- **Funciones avanzadas evaluadas.** Gráficos comprensibles, sensores con alternativa manual y retos semanales basados en registros. F06 comprueba medición física y agregados.
- **Diferenciación.** F05 añade sesiones activas con entrada libre, plantilla, rutina o repetición y biblioteca local acotada. F06 puede añadir consejos con revisión editorial y fuentes. El calendario y la introducción son complementos sujetos a evidencia.
- **Condicional y diferido.** Nutrición en F07 solo si supera viabilidad y prioridad. BLE, wearables, IA y nube quedan diferidos. El docente debe confirmar si exige autenticación o API externa. El perfil actual es local.
- **Criterios de producto.** Objetivos internos de ≥90 % de tareas sin ayuda, SUS ≥80 y cero fallos críticos. Se medirán en el protocolo, con denominador, dispositivo y resultados separados por versión.

## Principios

1. Mostrar primero la acción habitual y un valor legible. Abrir detalle y opciones avanzadas por elección.
2. Mantener atajos a los módulos sin duplicar su estado. Comunicar guardado, carga, error y pasos alternativos.
3. Mostrar fecha, unidad y origen del dato. El peso y sus cambios se presentan con lenguaje neutral. Calorías, distancia e IMC deben indicar las limitaciones de su cálculo.
4. Preservar registros e histórico. Priorizar funcionamiento offline, minimización de datos y opciones accesibles en claro y oscuro.
5. Favorecer una defensa que pueda seguir el camino formulario → provider → repositorio → SQLite o preferencias.

## Riesgos y decisiones abiertas

| Riesgo | Decisión para el equipo |
|---|---|
| La reorganización puede hacer más difíciles de descubrir Ajustes o Sensor. | Comparar el mapa actual y el propuesto con U01 y U08, y comprobar rutas secundarias. |
| La sesión activa puede desplazar el tiempo de los mínimos. | Aprobar un corte pequeño de F05 y mantener los CRUD utilizables en cada fase. |
| El sensor puede fallar por permisos, ausencia de hardware o cierre. | Mantener entrada manual y medir con un dispositivo físico antes de describir precisión. |
| La nutrición introduce datos de terceros, red y posibles costes. | Resolver cobertura dominicana, licencia, atribución y persistencia en el estudio de F07. |
| Diseñar para un conjunto reducido de personas puede favorecer un solo perfil. | Reclutar adultos con distintos hábitos y comodidad tecnológica. Revisar lenguaje, contraste y lectura ampliada. |

Consulta [requisitos](REQUIREMENTS.md), [decisiones](DECISIONS.md) y el [informe de fase](PHASE_02_REPORT.md).
