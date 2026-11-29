# Demostraciones de ejercicios · HyperFrames

Proyecto de autoría de los clips de la biblioteca de Entrenar. No forma parte de la app Flutter: genera los MP4 y pósteres de `assets/exercises/` y el manifiesto `media_manifest.json`.

```powershell
npm ci                                   # HyperFrames 0.9.107 y GSAP 3.15.0 fijados
node scripts/build.mjs --validate        # cinemática: huesos, apoyos, bucle, encuadre
node scripts/build.mjs --check --only strength_push_up   # hyperframes check + fotogramas
node scripts/build.mjs --render --jobs 2 --workers 1   # MP4, póster y manifiesto
node scripts/build.mjs --verify         # cobertura y decodificación de los MP4
```

Requisitos: Node 22 o superior, FFmpeg y FFprobe en el PATH, y Chrome. La documentación completa está en [docs/EXERCISE_MEDIA_PIPELINE.md](../../docs/EXERCISE_MEDIA_PIPELINE.md).
