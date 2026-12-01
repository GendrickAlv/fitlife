import 'package:fitlife/core/constants.dart';
import 'package:fitlife/core/theme/app_theme.dart';
import 'package:fitlife/core/utils/date_utils.dart';
import 'package:fitlife/data/database/app_database.dart';
import 'package:fitlife/data/models/activity.dart';
import 'package:fitlife/data/models/challenge.dart';
import 'package:fitlife/data/models/routine.dart';
import 'package:fitlife/data/repositories/activity_repository.dart';
import 'package:fitlife/data/repositories/challenge_repository.dart';
import 'package:fitlife/data/repositories/exercise_catalog_repository.dart';
import 'package:fitlife/data/repositories/routine_repository.dart';
import 'package:fitlife/data/repositories/step_repository.dart';
import 'package:fitlife/data/repositories/water_repository.dart';
import 'package:fitlife/providers/activity_provider.dart';
import 'package:fitlife/providers/challenge_provider.dart';
import 'package:fitlife/providers/exercise_catalog_provider.dart';
import 'package:fitlife/providers/hydration_provider.dart';
import 'package:fitlife/providers/routine_provider.dart';
import 'package:fitlife/providers/step_provider.dart';
import 'package:fitlife/screens/challenges/challenge_form_screen.dart';
import 'package:fitlife/screens/challenges/challenges_screen.dart';
import 'package:fitlife/screens/history/activity_form_screen.dart';
import 'package:fitlife/screens/history/history_screen.dart';
import 'package:fitlife/screens/routines/routine_detail_screen.dart';
import 'package:fitlife/screens/routines/routine_form_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    await initializeDateFormatting('es');
  });

  Widget wrapWithProviders(AppDatabase db, Widget home) {
    final routines = RoutineProvider(RoutineRepository(db));
    final activities = ActivityProvider(ActivityRepository(db));
    final hydration = HydrationProvider(WaterRepository(db));
    final steps = StepProvider(StepRepository(db));
    final challenges = ChallengeProvider(ChallengeRepository(db));
    final catalog = ExerciseCatalogProvider(ExerciseCatalogRepository());
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: routines),
        ChangeNotifierProvider.value(value: activities),
        ChangeNotifierProvider.value(value: hydration),
        ChangeNotifierProvider.value(value: steps),
        ChangeNotifierProvider.value(value: challenges),
        ChangeNotifierProvider.value(value: catalog),
      ],
      child: MaterialApp(key: UniqueKey(), theme: AppTheme.light, home: home),
    );
  }

  void setPhoneSize(WidgetTester tester, {double height = 1200}) {
    tester.view.physicalSize = Size(390 * 3, height * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  group('Retirada de calorías manuales', () {
    testWidgets(
      'crear rutina desde borrador guarda 0 kcal y editar conserva valor histórico',
      (tester) async {
        setPhoneSize(tester);
        final db = AppDatabase.forTesting();
        await tester.runAsync(() => db.database);
        addTearDown(() async => tester.runAsync(db.close));

        const exercise = Exercise(name: 'Sentadillas', sets: 3, reps: 12);
        final draft = Routine(
          name: 'Borrador piernas',
          category: 'Fuerza',
          difficulty: 'Intermedio',
          durationMinutes: 25,
          estimatedCalories: 350,
          exercises: const [exercise],
          createdAt: DateTime(2026, 1, 1),
        );

        await tester.pumpWidget(
          wrapWithProviders(db, RoutineFormScreen(draft: draft)),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('Calorías'), findsNothing);
        expect(find.textContaining('kcal'), findsNothing);

        await tester.tap(find.text('Crear rutina'));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump();

        final repo = RoutineRepository(db);
        final storedAfterCreate = (await tester.runAsync(repo.getAll))!;
        final created = storedAfterCreate.last;
        expect(created.name, 'Borrador piernas');
        expect(created.estimatedCalories, 0);

        // Insertar rutina histórica con 320 kcal y editarla: debe conservar 320.
        final legacyId = (await tester.runAsync(
          () => repo.insert(
            Routine(
              name: 'Rutina antigua',
              category: 'Cardio',
              difficulty: 'Principiante',
              durationMinutes: 30,
              estimatedCalories: 320,
              exercises: const [exercise],
              createdAt: DateTime(2026, 1, 1),
            ),
          ),
        ))!;
        final legacy = (await tester.runAsync(() => repo.getById(legacyId)))!;

        await tester.pumpWidget(
          wrapWithProviders(db, RoutineFormScreen(routine: legacy)),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('Calorías'), findsNothing);
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Nombre'),
          'Rutina antigua editada',
        );
        await tester.tap(find.text('Guardar cambios'));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump();

        final updated = (await tester.runAsync(() => repo.getById(legacyId)))!;
        expect(updated.name, 'Rutina antigua editada');
        expect(updated.estimatedCalories, 320);

        // Detalle de rutina no muestra kcal.
        await tester.pumpWidget(
          wrapWithProviders(db, RoutineDetailScreen(routine: updated)),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('kcal'), findsNothing);
        expect(find.text('30 min'), findsOneWidget);
      },
    );

    testWidgets(
      'actividad desde rutina antigua guarda 0 kcal; edición conserva histórico y HistoryScreen oculta kcal',
      (tester) async {
        setPhoneSize(tester);
        final db = AppDatabase.forTesting();
        await tester.runAsync(() => db.database);
        addTearDown(() async => tester.runAsync(db.close));

        final routineRepo = RoutineRepository(db);
        final oldRoutineId = (await tester.runAsync(
          () => routineRepo.insert(
            Routine(
              name: 'Cardio antiguo',
              category: 'Cardio',
              difficulty: 'Intermedio',
              durationMinutes: 40,
              estimatedCalories: 410,
              exercises: const [Exercise(name: 'Trote', sets: 1, reps: 1)],
              createdAt: DateTime(2026, 1, 1),
            ),
          ),
        ))!;
        final oldRoutine = (await tester.runAsync(
          () => routineRepo.getById(oldRoutineId),
        ))!;

        await tester.pumpWidget(
          wrapWithProviders(db, ActivityFormScreen(fromRoutine: oldRoutine)),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('Calorías'), findsNothing);
        expect(find.textContaining('kcal'), findsNothing);

        await tester.ensureVisible(find.text('Guardar actividad'));
        await tester.tap(find.text('Guardar actividad'));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump();

        final repo = ActivityRepository(db);
        final all = (await tester.runAsync(repo.getAll))!;
        expect(all, hasLength(1));
        expect(all.first.title, 'Cardio antiguo');
        expect(all.first.calories, 0);

        // Editar actividad histórica con 280 kcal debe conservar 280.
        final legacyId = (await tester.runAsync(
          () => repo.insert(
            Activity(
              title: 'Sesión histórica',
              category: 'Fuerza',
              durationMinutes: 45,
              calories: 280,
              date: DateTime.now().subtract(const Duration(hours: 2)),
            ),
          ),
        ))!;
        final legacy = (await tester.runAsync(() => repo.getAll()))!
            .firstWhere((a) => a.id == legacyId);

        await tester.pumpWidget(
          wrapWithProviders(db, ActivityFormScreen(activity: legacy)),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Título'),
          'Sesión histórica editada',
        );
        await tester.tap(find.text('Guardar cambios'));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump();

        final refreshed = (await tester.runAsync(() => repo.getAll()))!
            .firstWhere((a) => a.id == legacyId);
        expect(refreshed.title, 'Sesión histórica editada');
        expect(refreshed.calories, 280);

        // HistoryScreen no muestra kcal.
        final activities = ActivityProvider(repo);
        await tester.runAsync(activities.load);
        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: activities,
            child: MaterialApp(
              theme: AppTheme.light,
              home: const HistoryScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('kcal'), findsNothing);
        expect(find.text('Sesión histórica editada'), findsOneWidget);
      },
    );

    testWidgets(
      'retos nuevos excluyen calorías; reto histórico es legible, editable sin cambiar tipo y eliminable',
      (tester) async {
        setPhoneSize(tester);
        final db = AppDatabase.forTesting();
        await tester.runAsync(() => db.database);
        addTearDown(() async => tester.runAsync(db.close));

        // 1) Formulario nuevo excluye ChallengeType.calories.
        await tester.pumpWidget(
          wrapWithProviders(db, const ChallengeFormScreen()),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('type_calories')), findsNothing);
        expect(find.byKey(const ValueKey('type_workouts')), findsOneWidget);
        expect(find.byKey(const ValueKey('type_minutes')), findsOneWidget);
        expect(find.byKey(const ValueKey('type_water')), findsOneWidget);
        expect(find.byKey(const ValueKey('type_steps')), findsOneWidget);

        // 2) Reto histórico de calorías + reto activo de minutos.
        final chRepo = ChallengeRepository(db);
        final actRepo = ActivityRepository(db);
        final now = DateTime.now();
        final week = DateUtilsX.startOfWeek(now);
        await tester.runAsync(
          () => actRepo.insert(
            Activity(
              title: 'Carrera',
              category: 'Cardio',
              durationMinutes: 45,
              calories: 400,
              date: week.add(const Duration(hours: 10)),
            ),
          ),
        );
        final legacyId = (await tester.runAsync(
          () => chRepo.insert(
            Challenge(
              title: 'Reto kcal anterior',
              type: ChallengeType.calories,
              target: 2000,
              weekStart: week,
              createdAt: now,
            ),
          ),
        ))!;
        await tester.runAsync(
          () => chRepo.insert(
            Challenge(
              title: 'Reto minutos',
              type: ChallengeType.minutes,
              target: 150,
              weekStart: week,
              createdAt: now,
            ),
          ),
        );

        final activities = ActivityProvider(actRepo);
        final hydration = HydrationProvider(WaterRepository(db));
        final steps = StepProvider(StepRepository(db));
        final challenges = ChallengeProvider(chRepo);
        await tester.runAsync(
          () => Future.wait([
            activities.load(),
            hydration.load(),
            steps.load(),
            challenges.load(),
          ]),
        );

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: activities),
              ChangeNotifierProvider.value(value: hydration),
              ChangeNotifierProvider.value(value: steps),
              ChangeNotifierProvider.value(value: challenges),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const ChallengesScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Sin sugerencia de 2.000 kcal.
        expect(find.text('2.000 kcal'), findsNothing);
        // Reto histórico visible sin barra de progreso propia; solo 1 LinearProgressIndicator (del reto de minutos).
        expect(find.text('Reto kcal anterior'), findsOneWidget);
        expect(
          find.text('Reto anterior sin estimación disponible.'),
          findsOneWidget,
        );
        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        expect(find.text('45 / 150 min'), findsOneWidget);

        // Editar reto histórico conserva ChallengeType.calories.
        final legacy = challenges.challenges.firstWhere(
          (c) => c.id == legacyId,
        );
        await tester.pumpWidget(
          MultiProvider(
            providers: [ChangeNotifierProvider.value(value: challenges)],
            child: MaterialApp(
              theme: AppTheme.light,
              home: ChallengeFormScreen(challenge: legacy),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('type_workouts')), findsNothing);
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Título'),
          'Reto kcal renombrado',
        );
        await tester.tap(find.text('Guardar cambios'));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump();

        final updatedLegacy = (await tester.runAsync(chRepo.getAll))!
            .firstWhere((c) => c.id == legacyId);
        expect(updatedLegacy.title, 'Reto kcal renombrado');
        expect(updatedLegacy.type, ChallengeType.calories);

        // Eliminable.
        await tester.runAsync(() => challenges.delete(legacyId));
        final afterDelete = (await tester.runAsync(chRepo.getAll))!;
        expect(afterDelete.where((c) => c.id == legacyId), isEmpty);
      },
    );
  });
}
