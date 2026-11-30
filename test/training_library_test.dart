import 'dart:convert';
import 'dart:io';

import 'package:fitlife/core/theme/app_theme.dart';
import 'package:fitlife/core/training_facets.dart';
import 'package:fitlife/data/database/app_database.dart';
import 'package:fitlife/data/models/catalog_exercise.dart';
import 'package:fitlife/data/models/exercise_filter.dart';
import 'package:fitlife/data/models/routine.dart';
import 'package:fitlife/data/repositories/activity_repository.dart';
import 'package:fitlife/data/repositories/exercise_catalog_repository.dart';
import 'package:fitlife/data/repositories/routine_repository.dart';
import 'package:fitlife/providers/activity_provider.dart';
import 'package:fitlife/providers/exercise_catalog_provider.dart';
import 'package:fitlife/providers/routine_provider.dart';
import 'package:fitlife/screens/routines/library/exercise_detail_screen.dart';
import 'package:fitlife/screens/routines/library/exercise_library_screen.dart';
import 'package:fitlife/screens/routines/routine_form_screen.dart';
import 'package:fitlife/screens/routines/routines_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Map<String, Object?> _json(String path) =>
    (jsonDecode(File(path).readAsStringSync()) as Map).cast<String, Object?>();

ExerciseCatalog _loadFromDisk() => ExerciseCatalog.fromJson(
  catalog: _json(ExerciseCatalogRepository.catalogAsset),
  templates: _json(ExerciseCatalogRepository.templatesAsset),
  manifest: _json(ExerciseCatalogRepository.manifestAsset),
);

/// Repositorio que devuelve un catálogo ya leído (sin E/S en el test).
class _Preloaded extends ExerciseCatalogRepository {
  _Preloaded(this.catalog);
  final ExerciseCatalog catalog;
  @override
  Future<ExerciseCatalog> load() async => catalog;
}

List<String> _ids(Iterable<CatalogExercise> list) => [
  for (final e in list) e.id,
];

void main() {
  late ExerciseCatalog catalog;

  setUpAll(() async {
    sqfliteFfiInit();
    await initializeDateFormatting('es');
    catalog = _loadFromDisk();
  });

  group('TR-01 catálogo local', () {
    test('es coherente: IDs, facetas, rangos, fuentes y plantillas', () {
      final manifest = _json(ExerciseCatalogRepository.manifestAsset);
      final mediaIds = (manifest['media'] as Map).keys.cast<String>().toSet();
      expect(catalog.validate(mediaIdsDeclared: mediaIds), isEmpty);
      expect(catalog.schemaVersion, ExerciseCatalog.supportedSchema);
    });

    test(
      'tiene al menos 100 ejercicios únicos y cubre las seis modalidades',
      () {
        expect(catalog.exercises.length, greaterThanOrEqualTo(100));
        for (final m in TrainingFacets.modalities.keys) {
          expect(
            catalog.exercises.where((e) => e.modalities.contains(m)),
            isNotEmpty,
            reason: m,
          );
        }
        expect(catalog.templates.length, greaterThanOrEqualTo(12));
      },
    );

    test('cada ficha tiene su propia demostración local compatible', () {
      final manifest = _json(ExerciseCatalogRepository.manifestAsset);
      final media = (manifest['media'] as Map).cast<String, Object?>();
      expect(media.keys, unorderedEquals(_ids(catalog.exercises)));
      for (final entry in media.entries) {
        final m = (entry.value as Map).cast<String, Object?>();
        expect(catalog.byId(entry.key), isNotNull, reason: entry.key);
        final video = File(m['video'] as String);
        final poster = File(m['poster'] as String);
        expect(m['video'], 'assets/exercises/videos/${entry.key}.mp4');
        expect(m['poster'], 'assets/exercises/posters/${entry.key}.jpg');
        expect(video.lengthSync(), allOf(greaterThan(0), m['bytes']));
        expect(poster.lengthSync(), allOf(greaterThan(0), m['posterBytes']));
        expect(m['encoding'], 'avc-baseline-512-v1');
        expect(m['codec'], 'h264 Constrained Baseline');
        expect([m['width'], m['height'], m['fps']], [512, 512, 30]);
        expect(catalog.byId(entry.key)!.media, isNotNull);
      }
      expect(catalog.byId('strength_push_up')!.media, isNotNull);
    });

    test('pubspec declara las carpetas de la biblioteca', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      for (final dir in [
        'assets/exercises/',
        'assets/exercises/videos/',
        'assets/exercises/posters/',
      ]) {
        expect(pubspec, contains('- $dir'));
      }
    });

    test('el validador detecta referencias rotas', () {
      final broken = ExerciseCatalog(
        schemaVersion: 1,
        catalogVersion: 'x',
        sources: const [],
        exercises: [catalog.byId('strength_push_up')!],
        templates: [
          RoutineTemplate(
            id: 'tpl_x',
            name: 'X',
            modality: 'strength',
            routineCategory: 'Calistenia',
            difficulty: 'beginner',
            equipment: const ['bodyweight'],
            locations: const ['home'],
            estimatedMinutes: 10,
            description: '',
            exercises: const [
              TemplateExercise(exerciseId: 'no_existe', sets: 3, reps: 10),
              TemplateExercise(exerciseId: 'strength_push_up', sets: 3),
            ],
          ),
        ],
      );
      final issues = broken.validate();
      expect(issues.join('\n'), contains('inexistente'));
      expect(issues.join('\n'), contains('categoría de rutina no admitida'));
      expect(issues.join('\n'), contains('repeticiones fuera de 1–100'));
    });
  });

  group('TR-02 búsqueda y filtros', () {
    List<CatalogExercise> search(ExerciseFilter f) =>
        ExerciseFilter.rank(catalog.exercises.where(f.matches), f.query);

    test('alias, mayúsculas y tildes llevan al mismo ID', () {
      for (final q in [
        'pechadas',
        'flexiones',
        'push-up',
        'PUSH UP',
        'Péchadas',
      ]) {
        final ids = _ids(search(ExerciseFilter(query: q)));
        expect(ids, contains('strength_push_up'), reason: q);
      }
      expect(
        _ids(search(const ExerciseFilter(query: 'pechadas'))).first,
        'strength_push_up',
      );
    });

    test('Fuerza + Pecho + sin equipo', () {
      final r = search(
        const ExerciseFilter(
          modality: 'strength',
          muscleGroup: 'chest',
          equipment: {'none'},
        ),
      );
      expect(_ids(r), contains('strength_push_up'));
      expect(_ids(r), isNot(contains('strength_barbell_bench_press')));
      for (final e in r) {
        expect(e.primaryMuscles, contains('chest'));
        expect(e.needsNoEquipment, isTrue);
      }
    });

    test('el filtro de equipo distingue la bicicleta y el apoyo elevado', () {
      final cycling = search(
        const ExerciseFilter(modality: 'cardio', equipment: {'bicycle'}),
      );
      expect(_ids(cycling), ['cardio_cycling_outdoor']);
      final withoutEquipment = _ids(
        search(const ExerciseFilter(equipment: {'none'})),
      );
      expect(withoutEquipment, contains('strength_push_up'));
      expect(withoutEquipment, isNot(contains('cardio_cycling_outdoor')));
      expect(withoutEquipment, isNot(contains('calisthenics_incline_push_up')));
    });

    test('una modalidad no se confunde con un músculo o un entorno', () {
      final yoga = search(const ExerciseFilter(modality: 'yoga'));
      expect(yoga, isNotEmpty);
      expect(yoga.every((e) => e.modalities.contains('yoga')), isTrue);
      final gym = search(const ExerciseFilter(location: 'gym'));
      expect(gym.every((e) => e.locations.contains('gym')), isTrue);
    });

    test('yoga se registra por tiempo, no por repeticiones', () {
      final cat = catalog.byId('yoga_cat_cow')!;
      expect(cat.tracking, ExerciseTracking.duration);
      final entry = cat.toRoutineExercise();
      expect(entry.durationSeconds, greaterThan(0));
      expect(entry.reps, 0);
      expect(exerciseSummary(entry), contains(' s'));
    });
  });

  group('TR-05/TR-08 compatibilidad del modelo de rutina', () {
    test('JSON antiguo sin campos nuevos se lee como repeticiones', () {
      final old = Exercise.fromJson({
        'name': 'Plancha',
        'sets': 3,
        'reps': 30,
        'weightKg': null,
        'restSeconds': 45,
      });
      expect(old.tracking, ExerciseTracking.repetitions);
      expect(old.catalogExerciseId, isNull);
      expect(old.reps, 30);
      // Al guardarse de nuevo no aparecen claves nuevas.
      expect(old.toJson().keys, [
        'name',
        'sets',
        'reps',
        'weightKg',
        'restSeconds',
      ]);
    });

    test('una fila SQLite antigua abre igual', () {
      final r = Routine.fromMap({
        'id': 1,
        'name': 'Antigua',
        'description': '',
        'category': 'Fuerza',
        'difficulty': 'Principiante',
        'duration_minutes': 20,
        'estimated_calories': 100,
        'exercises': '[{"name":"Sentadillas","sets":3,"reps":12}]',
        'is_favorite': 0,
        'created_at': 0,
      });
      expect(
        r.exercises.single,
        const Exercise(name: 'Sentadillas', sets: 3, reps: 12),
      );
    });

    test('duración, distancia y enlace al catálogo se conservan', () {
      const e = Exercise(
        name: 'Caminata',
        sets: 1,
        reps: 0,
        tracking: ExerciseTracking.distance,
        distanceKm: 2.5,
        catalogExerciseId: 'cardio_walking',
      );
      final back = Exercise.fromJson(jsonDecode(jsonEncode(e.toJson())));
      expect(back, e);
      expect(exerciseSummary(back), '1 x 2,5 km');
      expect(
        exerciseSummary(
          const Exercise(
            name: 'Plancha',
            sets: 3,
            reps: 0,
            tracking: ExerciseTracking.duration,
            durationSeconds: 90,
            restSeconds: 30,
          ),
        ),
        '3 x 1 min 30 s · descanso 30 s',
      );
    });

    test('un ID retirado del catálogo no impide abrir la rutina', () {
      const e = Exercise(
        name: 'Retirado',
        sets: 3,
        reps: 8,
        catalogExerciseId: 'strength_ya_no_existe',
      );
      expect(catalog.byId(e.catalogExerciseId!), isNull);
      expect(exerciseSummary(e), '3 x 8');
    });
  });

  group('TR-06 plantillas', () {
    test('dos copias son independientes de la plantilla y entre sí', () async {
      final db = AppDatabase.forTesting();
      await db.database;
      addTearDown(db.close);
      final repo = RoutineRepository(db);
      final tpl = catalog.templates.first;
      final before = tpl.exercises.length;

      final a = tpl.toDraft(catalog);
      final b = tpl.toDraft(catalog);
      expect(a.id, isNull);
      final idA = await repo.insert(a);
      final idB = await repo.insert(b.copyWith(name: '${b.name} (2)'));
      final editedA = (await repo.getById(idA))!;
      await repo.update(
        editedA.copyWith(exercises: editedA.exercises.sublist(1)),
      );
      await repo.delete(idB);

      final stored = await repo.getAll();
      expect(stored.length, 1);
      expect(stored.single.exercises.length, before - 1);
      expect(tpl.exercises.length, before);
      expect(
        stored.single.exercises.every((e) => e.catalogExerciseId != null),
        isTrue,
      );
    });

    test('las categorías de las plantillas son las persistidas', () {
      for (final t in catalog.templates) {
        expect(
          TrainingFacets.routineCategoryFor.values,
          contains(t.routineCategory),
        );
        expect(t.toDraft(catalog).exercises.length, t.exercises.length);
      }
    });
  });

  group('pantallas', () {
    Widget app(AppDatabase db, Widget home) => MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => RoutineProvider(RoutineRepository(db))..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => ActivityProvider(ActivityRepository(db))..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => ExerciseCatalogProvider(_Preloaded(catalog))..load(),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: home,
      ),
    );

    void phone(WidgetTester tester, {double height = 1400}) {
      tester.view.physicalSize = Size(360 * 3, height * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
    }

    Future<List<Routine>> stored(WidgetTester tester, AppDatabase db) async =>
        (await tester.runAsync(() => RoutineRepository(db).getAll()))!;

    testWidgets(
      'TR-03 limpiar el vacío restaura los resultados de la modalidad',
      (tester) async {
        phone(tester);
        final db = AppDatabase.forTesting();
        await tester.runAsync(() => db.database);
        await tester.pumpWidget(
          app(db, const ExerciseLibraryScreen(modality: 'strength')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(FilterChip, 'Pecho'));
        await tester.pumpAndSettle();
        expect(find.text('Pechadas'), findsOneWidget);

        final search = find.byType(TextField);
        await tester.enterText(search, 'ejercicio inexistente');
        await tester.pumpAndSettle();
        expect(find.text('Sin coincidencias'), findsOneWidget);
        final clear = find.text('Limpiar filtros');
        expect(clear, findsOneWidget);
        await tester.tap(clear);
        await tester.pumpAndSettle();

        expect(tester.widget<TextField>(search).controller!.text, isEmpty);
        expect(
          tester
              .widget<FilterChip>(find.widgetWithText(FilterChip, 'Pecho'))
              .selected,
          isFalse,
        );
        expect(find.text('Sin coincidencias'), findsNothing);
        final fullCount = catalog.exercises
            .where((exercise) => exercise.modalities.contains('strength'))
            .length;
        expect(find.text('$fullCount ejercicios'), findsOneWidget);
      },
    );

    testWidgets('TR-03 selección múltiple devuelve ambos y conserva filtros', (
      tester,
    ) async {
      phone(tester);
      final db = AppDatabase.forTesting();
      await tester.runAsync(() => db.database);
      List<CatalogExercise>? result;
      await tester.pumpWidget(
        app(
          db,
          Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          const ExerciseLibraryScreen(selectionMode: true),
                    ),
                  );
                },
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'push-up');
      await tester.pumpAndSettle();
      expect(find.text('Pechadas'), findsOneWidget);
      await tester.tap(find.byTooltip('Seleccionar Pechadas'));
      await tester.pump();

      // Abrir una ficha y volver conserva búsqueda y selección.
      await tester.tap(find.text('Pechadas'));
      await tester.pumpAndSettle();
      expect(find.text('Quitar de la selección'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('push-up'), findsOneWidget);
      expect(find.byTooltip('Quitar Pechadas de la selección'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'gato');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Seleccionar Gato-vaca'));
      await tester.pump();
      expect(find.text('Añadir 2 ejercicios'), findsOneWidget);
      await tester.tap(find.text('Añadir 2 ejercicios'));
      await tester.pumpAndSettle();

      expect(_ids(result!), ['strength_push_up', 'yoga_cat_cow']);
      expect(
        await stored(tester, db),
        isEmpty,
        reason: 'seleccionar no guarda',
      );
    });

    testWidgets('TR-04/TR-07 añadir desde la biblioteca y guardar una vez', (
      tester,
    ) async {
      phone(tester, height: 1600);
      final db = AppDatabase.forTesting();
      await tester.runAsync(() => db.database);
      await tester.pumpWidget(app(db, const RoutineFormScreen()));
      await tester.pump();

      await tester.enterText(find.byType(TextFormField).first, 'Pecho en casa');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Duración (min)'),
        '20',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Calorías (kcal)'),
        '0',
      );
      await tester.tap(find.text('Añadir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Desde la biblioteca'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'pechadas');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Seleccionar Pechadas'));
      await tester.pump();
      await tester.tap(find.text('Añadir 1 ejercicio'));
      await tester.pumpAndSettle();

      expect(find.text('Pechadas'), findsOneWidget);
      expect(find.text('3 x 10 · descanso 60 s'), findsOneWidget);
      expect(await stored(tester, db), isEmpty, reason: 'aún sin confirmar');

      await tester.tap(find.text('Crear rutina'));
      await tester.tap(find.text('Crear rutina'), warnIfMissed: false);
      var rows = <Routine>[];
      for (var i = 0; i < 20 && rows.isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump();
        rows = await stored(tester, db);
      }
      await tester.pump(const Duration(seconds: 1));
      expect(rows.length, 1, reason: 'doble pulsación no duplica');
      expect(
        rows.single.exercises.single.catalogExerciseId,
        'strength_push_up',
      );
    });

    testWidgets('TR-07 cancelar una plantilla copiada no escribe', (
      tester,
    ) async {
      phone(tester);
      final db = AppDatabase.forTesting();
      await tester.runAsync(() => db.database);
      final draft = catalog.templates.first.toDraft(catalog);
      await tester.pumpWidget(
        app(
          db,
          Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => RoutineFormScreen(draft: draft),
                  ),
                ),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.text('Nueva rutina'), findsOneWidget);
      expect(find.text(draft.name), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(await stored(tester, db), isEmpty);
    });

    testWidgets('TR-09 la ficha funciona aunque el vídeo no se reproduzca', (
      tester,
    ) async {
      phone(tester, height: 1800);
      final db = AppDatabase.forTesting();
      await tester.runAsync(() => db.database);
      await tester.pumpWidget(
        app(
          db,
          ExerciseDetailScreen(exercise: catalog.byId('strength_push_up')!),
        ),
      );
      await tester.pump();
      expect(find.text('Pechadas'), findsOneWidget);
      expect(find.text('Cómo se hace'), findsOneWidget);
      expect(
        find.textContaining('Principal: Pecho', findRichText: true),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Reproducir demostración'), findsOneWidget);

      // En el entorno de pruebas no hay reproductor nativo: debe quedar el
      // póster con un aviso, sin bloquear Añadir a rutina.
      await tester.tap(find.text('Reproducir'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 9));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      expect(
        find.textContaining('no se puede reproducir en este dispositivo'),
        findsOneWidget,
      );
      expect(find.text('Añadir a rutina'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    const displayCases = [
      (320.0, 1.0),
      (320.0, 1.3),
      (320.0, 2.0),
      (360.0, 1.0),
      (360.0, 1.3),
      (360.0, 2.0),
    ];
    for (final (width, scale) in displayCases) {
      for (final dark in [false, true]) {
        testWidgets(
          'TR-10 a ${width.toInt()} dp y ${(scale * 100).round()} % (${dark ? 'oscuro' : 'claro'})',
          (tester) async {
            tester.view.physicalSize = Size(width * 3, 900 * 3);
            tester.view.devicePixelRatio = 3;
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(tester.view.reset);
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            final db = AppDatabase.forTesting();
            await tester.runAsync(() => db.database);
            Widget themed(Widget home) =>
                Theme(data: dark ? AppTheme.dark : AppTheme.light, child: home);
            await tester.pumpWidget(
              app(
                db,
                themed(const ExerciseLibraryScreen(modality: 'strength')),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            await tester.pumpWidget(
              app(
                db,
                themed(
                  ExerciseDetailScreen(
                    exercise: catalog.byId('strength_push_up')!,
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            await tester.pumpWidget(
              app(db, themed(const ExerciseLibraryScreen(selectionMode: true))),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    testWidgets('Entrenar › Explorar muestra modalidades y plantillas', (
      tester,
    ) async {
      phone(tester, height: 1800);
      final db = AppDatabase.forTesting(seed: true);
      await tester.runAsync(() => db.database);
      await tester.pumpWidget(app(db, const RoutinesScreen()));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      await tester.tap(find.text('Explorar'));
      await tester.pumpAndSettle();
      for (final m in TrainingFacets.modalities.values) {
        expect(find.text(m), findsOneWidget, reason: m);
      }
      expect(find.text('Rutinas de ejemplo'), findsOneWidget);

      await tester.tap(find.text('Fuerza'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Pecho'));
      await tester.pumpAndSettle();
      expect(find.text('Pechadas'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mis rutinas'));
      await tester.pumpAndSettle();
      expect(find.text('Buscar rutinas'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
