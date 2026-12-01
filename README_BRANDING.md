# Recursos de marca FitLife

PNG sin sombras ni degradados, preparados a partir de la imagen seleccionada. Se trazó el símbolo y se extrajo el contorno del wordmark de la referencia de 237 × 292 px; no se trata del original vectorial. Colores ajustados a la paleta acordada.

- `fitlife_symbol_*`: isotipo, 1024 × 1024, transparencia.
- `fitlife_logo_stacked_*`: marca vertical, 1024 × 1024, transparencia.
- `fitlife_logo_horizontal_*`: símbolo y nombre completo, 1280 × 450, transparencia.
- `light`: para fondo claro. `dark`: para fondo oscuro. `mono_black` y `mono_white`: un color.
- `fitlife_app_icon.png`: fondo sólido verde #205344, 1024 × 1024. No incluye esquinas redondeadas; Android aplica su máscara.
- `fitlife_adaptive_foreground.png`: capa transparente, 1024 × 1024; usar sobre #205344 y verificar recorte en launcher Android.

## Flutter
El manifiesto de Flutter carga los PNG originales bajo `flutter.assets`.

```yaml
flutter:
  assets:
    - assets/branding/
```

`FitLifeMark` elige la variante por tema. Hoy usa el wordmark horizontal y Acerca de utiliza el símbolo. En Android, `@mipmap/ic_launcher` apunta a las densidades clásicas o al recurso adaptativo de API 26 en adelante. [Tema y recursos](docs/DESIGN_SYSTEM.md)

## Web y Windows

- Web usa `fitlife_app_icon.png` para `web/favicon.png` (32 × 32) y los íconos de instalación de 192 y 512 px. Las variantes `maskable` usan `fitlife_adaptive_foreground.png` sobre el mismo fondo verde `#205344`.
- Windows usa `fitlife_app_icon.png` en `windows/runner/resources/app_icon.ico`, con tamaños de 16, 32, 48 y 256 px. `Runner.rc` lo incorpora al ejecutable.
