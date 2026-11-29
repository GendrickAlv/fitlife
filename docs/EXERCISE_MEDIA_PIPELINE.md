# Pipeline de demostraciones animadas (HyperFrames)

Las demostraciones son clips MP4 originales de una figura 2D plana. Se crean **fuera de la app** con HyperFrames y Flutter solo reproduce los archivos empaquetados. No hay IA, red, WebView ni servicios de pago en el teléfono. [Biblioteca](TRAINING_LIBRARY.md) · [Fuentes](EXERCISE_CATALOG_SOURCES.md)

## Herramienta y requisitos

| Elemento | Versión usada | Nota |
|---|---|---|
| [HyperFrames](https://github.com/heygen-com/hyperframes) | 0.9.107, fijada en `media/hyperframes/package.json` | Apache 2.0. Renderiza HTML/JS a MP4 recorriendo una línea de tiempo pausada fotograma a fotograma |
| GSAP | 3.15.0, fijada | Solo como reloj de la línea de tiempo. Se copia localmente sin CDN |
| Node.js | 22 o superior (verificado con 24.13.0) | |
| FFmpeg y FFprobe | Verificado con 9.0.2 | Recodificación final, póster y metadatos |
| Chrome | Del sistema | HyperFrames lo usa en modo headless |

Todo se instala localmente en `media/hyperframes/node_modules`, que no se sube a Git. La licencia de la herramienta no da derechos sobre imágenes de terceros, y aquí no se usa ninguna: la figura, el equipamiento y la paleta se dibujan con SVG propio.

```powershell
cd media/hyperframes
npm ci
```

El script desactiva la telemetría de la CLI con `HYPERFRAMES_NO_TELEMETRY=1` y `DO_NOT_TRACK=1`.

## Estructura

```
media/hyperframes/
  package.json / package-lock.json   versiones fijadas
  shared/rig.js                      figura, zonas musculares, equipamiento y cinemática
  compositions/<id>.js               un archivo por ejercicio: cámara, duración y pose(t)
  scripts/build.mjs                  validación, proyecto HyperFrames, check, render, póster y manifiesto
  preview.html                       revisión rápida de fotogramas en el navegador
  build/, renders/                   generados (ignorados por Git)
assets/exercises/
  videos/<id>.mp4   posters/<id>.jpg   media_manifest.json
```

## El rig

- La figura es neutral, sin cara, brillos, sombras ni volumen. Cada segmento es una cápsula plana (tronco, brazos, antebrazos, muslos, piernas, pies y cabeza) con longitudes fijas (`R.L`). En vista lateral, los miembros del lado lejano se dibujan más oscuros y detrás del tronco.
- Cada ejercicio devuelve las articulaciones para un instante `t`. Los miembros con un extremo apoyado (manos en el suelo, pies, barra) se resuelven con cinemática inversa de dos huesos (`R.ik`), así que el apoyo no se desliza.
- **Zonas musculares.** `build.mjs` lee los músculos principales y secundarios de la ficha en `catalog.json` e inyecta esa lista en el clip, de modo que ficha y clip comparten una sola fuente.
  - El principal se dibuja con relleno terracota `#8A5132`.
  - Los secundarios llevan un rayado diagonal terracota sobre `#EBCDB8`, para que no dependan solo del color.
  - Cada zona va en la cara anatómica correcta del segmento: anterior o posterior según la orientación.
  - En vista frontal solo se dibujan las zonas visibles desde delante, y la ficha lista las ocultas.
  - Si una ficha no tiene músculos y sí la zona `spine` (por ejemplo, gato-vaca), se muestra una línea punteada de movilidad, no un músculo.
- **Determinismo.** El dibujo depende solo de `t`, y la línea de tiempo pausada de GSAP solo lleva `t` al rig. No se usan `Date.now`, azar ni temporizadores.

## Validación automática

`node scripts/build.mjs --validate` evalúa cada composición en Node, sin navegador, a 30 fps:

- **Longitud de huesos constante.** Tolerancia de 1,5 px, para que nada se estire.
- **Apoyos fijos.** Los puntos declarados en `contacts` (manos o pies apoyados) no pueden moverse más de 0,75 px.
- **Bucle sin salto.** La pose de `t = 0` debe coincidir con la de `t = duración`.
- **Encuadre.** Todos los puntos deben quedar dentro de la cámara.

`--check` genera el proyecto HyperFrames de cada clip y ejecuta `hyperframes check`, que cubre lint, errores de ejecución, layout, contraste y calidad. También guarda fotogramas de inicio, fases intermedias y póster en `renders/snapshots/<id>/contact-sheet.jpg` para la revisión visual.

## Render

```powershell
cd media/hyperframes
node scripts/build.mjs --validate
node scripts/build.mjs --check --only strength_push_up
node scripts/build.mjs --render
```

`--render` hace lo siguiente por cada clip:

1. Ejecuta `hyperframes render` a 30 fps y 540 × 540, con calidad `standard`.
2. Recodifica con FFmpeg a H.264 Main 3.1, `yuv420p`, sin audio, CRF 30 y `+faststart`. Este perfil es compatible con los decodificadores de Android.
3. Extrae el póster JPG en `posterTime`.
4. Actualiza `assets/exercises/media_manifest.json` con ruta, vista, duración, resolución, códec, bytes, versión del rig y de HyperFrames, fecha, estado de revisión y errores cinemáticos medidos.

Los parámetros se eligieron por estas razones:

- **Lienzo cuadrado de 540 px.** Encaja en la ficha a cualquier ancho.
- **30 fps.** Da un movimiento suave.
- **Entre 6 y 8 s.** Cubre dos repeticiones o un ciclo completo de una postura.
- **Tamaño.** Los colores planos comprimen muy bien, y cada clip ocupa entre 20 y 60 KB, muy por debajo del presupuesto de 0,2–0,6 MB por clip.

## Añadir una demostración

1. La ficha debe existir en `catalog.json` y tener instrucciones revisadas.
2. Crea `compositions/<id>.js` a partir del ejemplo más parecido (pechadas, sentadilla, curl, jalón, jumping jack o gato-vaca). Define `camera`, `duration`, un número entero de ciclos, `posterTime`, `contacts` y `pose(t)`.
3. Revisa con `preview.html?ex=<id>&n=8&size=200` (servido con `python -m http.server` desde `media/hyperframes`), `--validate` y `--check`. Mira el contact sheet: inicio, fase media, final y retorno.
4. Haz el render y ejecuta `flutter test test/training_library_test.dart`, que comprueba que cada medio del manifiesto existe y corresponde a una ficha.
5. Un clip nuevo queda en `reviewStatus: "pending_review"` hasta que el equipo, y de ser posible un profesional, revise la técnica.

Si un movimiento no se puede representar correctamente en 2D, se deja sin clip. La ficha conserva sus instrucciones y muestra «Demostración no disponible», y la falta queda registrada en el informe. No se reutiliza el clip de otro ejercicio.

## Reproducción en Flutter

`ExerciseDemo` (`lib/screens/routines/library/exercise_demo.dart`) usa `video_player` con `VideoPlayerController.asset`:

- Muestra el póster de entrada. El vídeo se crea al pulsar **Reproducir**, en bucle y sin sonido.
- Se pausa al abrir otra ruta o al pasar a segundo plano, y libera el controlador en `dispose`.
- Nunca se crean controladores en listas.
- `video_player` tiene implementación oficial para Android, iOS, macOS y Web. En Windows y Linux, o si la carga falla o no responde en 8 s, queda el póster con un aviso y no se bloquea ninguna acción.
- Dependencia añadida: `video_player` ^2.14.1. El lock solo suma paquetes nuevos y no cambia versiones existentes.

## Presupuesto

El presupuesto orientativo es de 25 MB para todo el conjunto. El tamaño real de los clips se registra en el manifiesto y en el [informe](TRAINING_LIBRARY_REPORT.md). Con el tamaño actual, cubrir más de 100 fichas costaría alrededor de 5 MB, así que el límite real es el tiempo de autoría y revisión, no el almacenamiento.
