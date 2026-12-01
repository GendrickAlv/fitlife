# FitLife

**Tu compañero de entrenamiento, peso, hidratación y pasos.** FitLife es una aplicación Flutter que reúne en un solo lugar el registro de rutinas, el historial de actividades, el seguimiento de peso, la hidratación diaria, un contador de pasos con acelerómetro y desafíos semanales, con gráficos estadísticos y todos los datos guardados localmente en SQLite.

![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-sqflite-003B57?logo=sqlite&logoColor=white)
![Provider](https://img.shields.io/badge/Estado-Provider-6C63FF)
![Plataformas](https://img.shields.io/badge/Plataformas-Android%20%7C%20Web%20%7C%20Windows-00BFA6)
![Licencia](https://img.shields.io/badge/Licencia-MIT-green)

Proyecto universitario — **Equipo 4**. Repositorio: <https://github.com/GendrickAlv/fitlife>

Android es la plataforma principal. La interfaz en español ofrece Hoy, Entrenar, Registro y Progreso en tema claro y oscuro. Consulta la verificación por plataforma y las evidencias de Fase 03. [Informe de Fase 03](docs/PHASE_03_REPORT.md)

## Capturas de pantalla

Render de la app Flutter con datos de prueba a 360 × 800 dp.

| Hoy claro | Hoy oscuro | Entrenar |
|:---:|:---:|:---:|
| ![Hoy claro](docs/screenshots/phase03/01-hoy-agua-claro.png) | ![Hoy oscuro](docs/screenshots/phase03/02-hoy-agua-oscuro.png) | ![Entrenar](docs/screenshots/phase03/06-entrenar.png) |

Las capturas anteriores se conservan en su carpeta original. [Evidencia de Fase 03](docs/screenshots/phase03/) · [Capturas históricas](docs/screenshots/)

## Funcionalidades

- **Hoy** muestra una semana seleccionable (`L M W J V S D`) y las cifras de hidratación, peso, pasos y entrenamiento, con silueta personalizable y accesos para registrar datos.
- **Bienestar** ofrece un consejo destacado antes del calendario de Hoy y un catálogo de 15 fichas educativas disponibles sin conexión. Cada ficha incluye su fuente y su ámbito de aplicación.
- **Arranque y bienvenida local**. Pantalla de arranque nativa en Android, detección de usuarios previos y configuración opcional de nombre, altura, enfoque semanal, silueta y apariencia. El flujo se puede abrir de nuevo desde **Perfil y ajustes**.
- **Registro de rutinas**: crear, ver, editar y eliminar rutinas con lista de ejercicios (series, repeticiones, peso y descanso), categoría, dificultad, favoritas, búsqueda y filtros. Se incluyen 4 rutinas de ejemplo.
- **Historial de actividades**: registrar entrenamientos (también a partir de una rutina), filtrar por periodo y categoría, editar y eliminar con *Deshacer*.
- **Seguimiento de peso**: registros con fecha y nota, variación, IMC y gráfico de evolución.
- **Hidratación**: botones rápidos (150, 250, 330 y 500 ml), cantidad personalizada, meta diaria y gráfico semanal.
- **Sensor de pasos**: contador con acelerómetro (`sensors_plus`) y alternativa manual si el dispositivo no lo soporta.
- **Desafíos semanales**: cinco tipos de desafío cuyo progreso se calcula a partir de los demás datos.
- **Progreso**: gráficos de barras, líneas y circular con `fl_chart` (7 o 30 días).
- **Perfil y ajustes**: nombre, estatura, peso objetivo, metas y tema (claro, oscuro o sistema).

## Cumplimiento de requisitos

| Requisito | Cómo se cumple | Archivo(s) |
|---|---|---|
| Flutter & Dart | App Flutter con Dart 3.14, Material 3 y análisis estático con `flutter analyze` | `pubspec.yaml`, `lib/` |
| Interfaz profesional | Material 3 claro y oscuro con roles explícitos, logo oficial, estados vacíos, avisos de carga y errores | `lib/core/theme/app_theme.dart`, `lib/widgets/` |
| Navegación | `NavigationBar` con Hoy, Entrenar, Registro y Progreso en `IndexedStack`, con rutas secundarias | `lib/screens/shell/home_shell.dart`, `lib/core/routes.dart` |
| Formularios con validación | `Form` + `TextFormField` con la clase `Validators` y reglas por campo | `lib/core/utils/validators.dart`, `lib/screens/routines/form_helpers.dart`, formularios en `lib/screens/**` |
| Consumo de datos local | Repositorios sobre SQLite y SharedPreferences; datos de ejemplo al crear la base | `lib/data/repositories/`, `lib/data/database/app_database.dart` |
| CRUD completo | Crear, leer, actualizar y eliminar en rutinas, actividades, peso, agua y desafíos | `lib/data/repositories/*_repository.dart`, `lib/providers/` |
| Gestión de estado | `Provider` + `ChangeNotifier` con `MultiProvider` | `lib/app.dart`, `lib/providers/` |
| Persistencia SQLite | `sqflite` (móvil), `sqflite_common_ffi` (escritorio) y `sqflite_common_ffi_web` (web) | `lib/data/database/` |
| Registro de rutinas | Pantallas de lista, detalle y formulario | `lib/screens/routines/` |
| Seguimiento de peso | Lista, formulario, resumen e IMC, gráfico | `lib/screens/weight/`, `lib/providers/weight_provider.dart` |
| Hidratación | Registro rápido, meta diaria y gráfico | `lib/screens/hydration/`, `lib/providers/hydration_provider.dart` |
| Historial de actividades | Lista filtrable con edición y borrado con deshacer | `lib/screens/history/` |
| Gráficos estadísticos | `fl_chart`: barras, líneas y circular | `lib/screens/stats/`, `lib/screens/weight/weight_chart.dart`, `lib/screens/hydration/hydration_chart.dart` |
| Integración con sensores | Acelerómetro con detección de picos | `lib/providers/step_provider.dart`, `lib/screens/sensors/step_counter_screen.dart` |
| Desafíos semanales | Tipos, formulario y progreso calculado | `lib/providers/challenge_provider.dart`, `lib/screens/challenges/` |
| Documentación técnica | Documentación técnica, manual de usuario y guion de presentación | [`docs/`](docs/) |
| Repositorio GitHub | Código publicado en GitHub | <https://github.com/GendrickAlv/fitlife> |

## Stack tecnológico

| Área | Tecnología |
|---|---|
| Framework | Flutter 3.50 (UI en el paquete `material_ui`) y Dart `^3.14.0` |
| Estado | `provider` ^6.1.5+1 |
| Base de datos | `sqflite` ^2.4.6, `sqflite_common_ffi` ^2.4.7, `sqflite_common_ffi_web` ^1.2.2, `path` |
| Preferencias | `shared_preferences` ^2.5.6 |
| Gráficos | `fl_chart` ^1.3.1 |
| Sensores | `sensors_plus` ^7.1.1 |
| Internacionalización | `intl` ^0.20.3 y `flutter_localizations` (locale `es`) |
| Calidad | `flutter_lints` ^6.0.0, `flutter_test` |

## Estructura del proyecto

```text
fitlife/
├── lib/
│   ├── main.dart                 # Inicializa la fábrica de BD, intl y arranca la app
│   ├── app.dart                  # MultiProvider + MaterialApp (tema, localización)
│   ├── core/
│   │   ├── constants.dart        # Categorías, dificultades, ChallengeType, metas por defecto
│   │   ├── theme/app_theme.dart
│   │   └── utils/                # date_utils, formatters, validators
│   ├── data/
│   │   ├── database/             # app_database.dart y db_platform{,_io,_web}.dart
│   │   ├── models/               # routine, activity, weight_entry, water_entry,
│   │   │                         # challenge, step_record, user_profile
│   │   └── repositories/         # un repositorio por tabla + profile (SharedPreferences)
│   ├── providers/                # routine, activity, weight, hydration, challenge, step, profile
│   ├── screens/
│   │   ├── shell/                # HomeShell (NavigationBar de 4 destinos)
│   │   ├── onboarding/           # OnboardingGate, OnboardingFlow, OnboardingScaffold
│   │   ├── dashboard/            # Hoy
│   │   ├── routines/             # lista, detalle, formulario, biblioteca y exploración
│   │   ├── history/              # historial y formulario de actividad
│   │   ├── stats/                # Progreso (pestañas y gráficos)
│   │   ├── weight/  hydration/  challenges/  sensors/  settings/
│   ├── services/                 # OnboardingService (preferencias UI locales)
│   └── widgets/                  # EmptyState, LoadingNotice, LoadNotice, SectionHeader,
│                                 # ConfirmDialog, ChartValues, AppSnack
├── test/                         # Pruebas unitarias, de repositorios y de widgets
├── docs/                         # Documentación, manual, presentación y capturas
├── web/                          # index.html, sqlite3.wasm, sqflite_sw.js
├── android/  windows/
└── pubspec.yaml
```

## Instalación y ejecución

### Requisitos previos

1. Instalar Flutter con Dart `^3.14.0` siguiendo la [guía oficial](https://docs.flutter.dev/get-started/install). La fase 01 usa Flutter 3.50.1 con Dart 3.14.0.
2. Comprobar el entorno con `flutter doctor -v`. Para Android, configurar el SDK y tener un emulador o un dispositivo con depuración USB.
3. Clonar el repositorio e instalar dependencias:

```bash
git clone https://github.com/GendrickAlv/fitlife.git
cd fitlife
flutter pub get
```

### Android

Con un dispositivo físico con depuración USB o con un emulador iniciado, identifica el dispositivo con `flutter devices` y sustituye `ID_ANDROID` por el identificador que muestra Flutter.

```bash
flutter devices
flutter run -d ID_ANDROID
flutter build apk --debug
```

En PowerShell, si `flutter pub get` falla al crear los enlaces de plugins de Windows y solo vas a trabajar en Android o Web, ejecuta `$env:FLUTTER_WINDOWS = 'false'` en esa terminal y vuelve a ejecutar el comando. La variable se aplica a esa sesión. Para compilar Windows, usa los requisitos de la sección correspondiente.

### Web (Chrome)

```bash
flutter run -d chrome
```

En web, SQLite se ejecuta compilado a WebAssembly mediante `sqflite_common_ffi_web`. Por eso el proyecto incluye los archivos `web/sqlite3.wasm` y `web/sqflite_sw.js`, que deben permanecer en la carpeta `web/`. Los datos se guardan en el navegador (IndexedDB). El acelerómetro puede no estar disponible en escritorio; en ese caso la pantalla de pasos ofrece el registro manual.

### Windows

```bash
flutter run -d windows
```

Requiere Visual Studio con la carga de trabajo **"Desarrollo para el escritorio con C++"** (Desktop development with C++) y el **Modo de desarrollador** de Windows activado (necesario para los enlaces simbólicos de los plugins).

### Pruebas y análisis

```bash
flutter test
flutter analyze
```

## Documentación

- [Reporte de estabilización y verificación de la fase 01](docs/PHASE_01_REPORT.md)
- [Investigación y definición del producto en la fase 02](docs/PHASE_02_REPORT.md)
- [Rediseño y verificación de la fase 03](docs/PHASE_03_REPORT.md)
- [Sistema de diseño](docs/DESIGN_SYSTEM.md)
- [Recursos de marca](README_BRANDING.md)
- [Documentación técnica](docs/DOCUMENTACION_TECNICA.md)
- [Manual de usuario](docs/MANUAL_USUARIO.md)
- [Guion de presentación y defensa](docs/PRESENTACION.md)

## Equipo

**Equipo 4 — integrantes:**

- Angel Méndez
- Emanuel Almonte
- Gendrick Álvarez
- Jair López
- Marvin Ramírez

## Licencia

Este proyecto se distribuye bajo la licencia **MIT**. Consulta el archivo `LICENSE`.
