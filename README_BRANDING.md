# Recursos de marca FitLife

PNG sin sombras ni degradados, preparados a partir de la imagen seleccionada. Se trazó el símbolo y se extrajo el contorno del wordmark de la referencia de 237 × 292 px; no se trata del original vectorial. Colores ajustados a la paleta acordada.

- `fitlife_symbol_*`: isotipo, 1024 × 1024, transparencia.
- `fitlife_logo_stacked_*`: marca vertical, 1024 × 1024, transparencia.
- `fitlife_logo_horizontal_*`: símbolo y nombre completo, 1280 × 450, transparencia.
- `light`: para fondo claro. `dark`: para fondo oscuro. `mono_black` y `mono_white`: un color.
- `fitlife_app_icon.png`: fondo sólido verde #205344, 1024 × 1024. No incluye esquinas redondeadas; Android aplica su máscara.
- `fitlife_adaptive_foreground.png`: capa transparente, 1024 × 1024; usar sobre #205344 y verificar recorte en launcher Android.

## Flutter
Copiar `assets/branding/` a la raíz del repositorio. Agregar bajo la sección `flutter:` existente de `pubspec.yaml` (sin duplicar `assets:`):

```yaml
flutter:
  assets:
    - assets/branding/
```

Ejemplo: `Image.asset('assets/branding/fitlife_symbol_light.png', width: 48)`; seleccionar `dark` cuando `Theme.of(context).brightness == Brightness.dark`. Para el icono del launcher, configurar la generación de iconos en una etapa posterior; copiar un PNG no cambia el icono instalado.
