import 'dart:async';

import 'package:fitlife/app.dart';
import 'package:fitlife/core/theme/app_theme.dart';
import 'package:fitlife/data/database/app_database.dart';
import 'package:fitlife/data/models/activity.dart';
import 'package:fitlife/data/models/water_entry.dart';
import 'package:fitlife/data/models/weight_entry.dart';
import 'package:fitlife/data/repositories/activity_repository.dart';
import 'package:fitlife/data/repositories/challenge_repository.dart';
import 'package:fitlife/data/repositories/exercise_catalog_repository.dart';
import 'package:fitlife/data/repositories/profile_repository.dart';
import 'package:fitlife/data/repositories/routine_repository.dart';
import 'package:fitlife/data/repositories/step_repository.dart';
import 'package:fitlife/data/repositories/water_repository.dart';
import 'package:fitlife/data/repositories/weight_repository.dart';
import 'package:fitlife/providers/activity_provider.dart';
import 'package:fitlife/providers/challenge_provider.dart';
import 'package:fitlife/providers/exercise_catalog_provider.dart';
import 'package:fitlife/providers/hydration_provider.dart';
import 'package:fitlife/providers/profile_provider.dart';
import 'package:fitlife/providers/routine_provider.dart';
import 'package:fitlife/providers/step_provider.dart';
import 'package:fitlife/providers/weight_provider.dart';
import 'package:fitlife/screens/onboarding/onboarding_flow.dart';
import 'package:fitlife/screens/onboarding/onboarding_gate.dart';
import 'package:fitlife/screens/shell/home_shell.dart';
import 'package:fitlife/services/onboarding_service.dart';
import 'package:fitlife/widgets/fit_life_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'support/failing_preferences.dart';

const _snapshotKey = 'flutter.e04_onboarding_snapshot';

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    await initializeDateFormatting('es');
  });

  Future<void> pumpApp(
    WidgetTester tester,
    AppDatabase db, {
    double width = 360,
    double scale = 1.0,
    Brightness brightness = Brightness.light,
  }) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(() {
      tester.platformDispatcher.clearPlatformBrightnessTestValue();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      tester.view.reset();
    });
    await tester.runAsync(() async {
      await db.database;
      await tester.pumpWidget(FitLifeApp(database: db));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 250));
    });
    await tester.pumpAndSettle();
  }

  testWidgets('primera ejecución muestra Bienvenida y permite omitir', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase.forTesting();
    addTearDown(db.close);

    await pumpApp(tester, db);
    expect(find.byType(OnboardingFlow), findsOneWidget);
    expect(find.text('Bienvenido a FitLife'), findsOneWidget);

    await tester.tap(find.text('Configurar después'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomeShell), findsOneWidget);
    final reopened = OnboardingService();
    await reopened.load();
    expect(reopened.status, OnboardingStatus.skipped);
  });

  testWidgets(
    'flujo completo guarda preferencias, silueta y tema sin perder borrador',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = AppDatabase.forTesting();
      addTearDown(db.close);

      await pumpApp(tester, db);
      await tester.tap(find.text('Comenzar'));
      await tester.pumpAndSettle();

      expect(find.text('1 de 3'), findsOneWidget);
      expect(find.text('Sobre ti'), findsOneWidget);

      // Validación de altura inválida antes de avanzar.
      await tester.enterText(
        find.byKey(const ValueKey('onboarding-name')),
        'Lucía',
      );
      await tester.enterText(
        find.byKey(const ValueKey('onboarding-height')),
        '40',
      );
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('1 de 3'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('onboarding-height')),
        '166',
      );
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();

      expect(find.text('2 de 3'), findsOneWidget);
      await tester.tap(find.text('Ganar fuerza'));
      await tester.tap(find.text('3'));
      await tester.drag(find.byType(ListView), const Offset(0, -160));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();

      expect(find.text('3 de 3'), findsOneWidget);
      await tester.tap(find.text('Femenina'));
      await tester.tap(find.text('Oscuro'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      // Retroceder al paso 1 debe conservar el borrador ingresado.
      await tester.tap(find.byTooltip('Atrás'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Atrás'));
      await tester.pumpAndSettle();
      expect(find.text('Lucía'), findsOneWidget);

      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -160));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Empezar'));
      await tester.tap(find.text('Empezar'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeShell), findsOneWidget);
      expect(find.textContaining('Lucía'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      final reopened = OnboardingService();
      await reopened.load();
      expect(reopened.status, OnboardingStatus.completed);
      expect(reopened.silhouetteStyle, SilhouetteStyle.feminine);
      expect(reopened.focusGoals, {OnboardingGoal.strength});
      expect(prefs.getString('profile_theme_mode'), 'dark');
    },
  );

  testWidgets(
    'usuario previo con registros SQLite conserva datos y va directo a Hoy',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final now = DateTime.now();
      await tester.runAsync(() async {
        await db.database;
        await ActivityRepository(db).insert(
          Activity(
            title: 'Carrera previa',
            category: 'Cardio',
            durationMinutes: 30,
            calories: 250,
            date: now,
          ),
        );
        await WaterRepository(db).insert(WaterEntry(amountMl: 500, date: now));
        await WeightRepository(db).insert(WeightEntry(weightKg: 70, date: now));
      });

      await pumpApp(tester, db);
      expect(find.byType(HomeShell), findsOneWidget);
      expect(find.byType(OnboardingFlow), findsNothing);
      expect(find.text('0,5 L / 2,5 L'), findsOneWidget);
      final service = Provider.of<OnboardingService>(
        tester.element(find.byType(HomeShell)),
        listen: false,
      );
      expect(service.status, OnboardingStatus.legacy);
    },
  );

  testWidgets('onboarding a 320 dp, escala 200% y modo oscuro sin desbordes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase.forTesting();
    addTearDown(db.close);

    await pumpApp(
      tester,
      db,
      width: 320,
      scale: 2.0,
      brightness: Brightness.dark,
    );
    expect(find.text('Bienvenido a FitLife'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(find.text('Comenzar'), 100);
    await tester.tap(find.text('Comenzar'));
    await tester.pumpAndSettle();
    expect(find.text('Sobre ti'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('carga retrasada con registro previo no muestra bienvenida', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase.forTesting();
    addTearDown(db.close);
    await tester.runAsync(() => db.database);

    final gateCompleter = Completer<List<Activity>>();
    final delayedRepo = _DelayedActivityRepository(
      db,
      () => gateCompleter.future,
    );
    final activities = ActivityProvider(delayedRepo)..load();
    final water = HydrationProvider(WaterRepository(db));
    final weight = WeightProvider(WeightRepository(db));
    final routines = RoutineProvider(RoutineRepository(db));
    final steps = StepProvider(StepRepository(db));
    final challenges = ChallengeProvider(ChallengeRepository(db));
    final catalog = ExerciseCatalogProvider(ExerciseCatalogRepository());
    final profile = ProfileProvider(const ProfileRepository());
    final onboarding = OnboardingService();
    await tester.runAsync(() async {
      await Future.wait([
        water.load(),
        weight.load(),
        routines.load(),
        steps.load(),
        challenges.load(),
        profile.load(),
        onboarding.load(),
      ]);
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: routines),
          ChangeNotifierProvider.value(value: activities),
          ChangeNotifierProvider.value(value: weight),
          ChangeNotifierProvider.value(value: water),
          ChangeNotifierProvider.value(value: steps),
          ChangeNotifierProvider.value(value: challenges),
          ChangeNotifierProvider.value(value: catalog),
          ChangeNotifierProvider.value(value: profile),
          ChangeNotifierProvider.value(value: onboarding),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('es'),
          supportedLocales: const [Locale('es')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const OnboardingGate(),
        ),
      ),
    );
    await tester.pump();
    // Mientras SQLite sigue cargando, permanece en splash sin mostrar bienvenida.
    expect(find.byType(OnboardingFlow), findsNothing);
    expect(find.byType(HomeShell), findsNothing);

    gateCompleter.complete([
      Activity(
        title: 'Registro previo',
        category: 'Cardio',
        durationMinutes: 20,
        calories: 140,
        date: DateTime.now(),
      ),
    ]);
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingFlow), findsNothing);
    expect(find.byType(HomeShell), findsOneWidget);
    expect(onboarding.status, OnboardingStatus.legacy);
  });

  testWidgets(
    'error al consultar registros previos no deduce primera instalación',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      await tester.runAsync(() => db.database);

      final failingRepo = _FailingActivityRepository(db);
      final activities = ActivityProvider(failingRepo);
      final water = HydrationProvider(WaterRepository(db));
      final weight = WeightProvider(WeightRepository(db));
      final routines = RoutineProvider(RoutineRepository(db));
      final steps = StepProvider(StepRepository(db));
      final challenges = ChallengeProvider(ChallengeRepository(db));
      final catalog = ExerciseCatalogProvider(ExerciseCatalogRepository());
      final profile = ProfileProvider(const ProfileRepository());
      final onboarding = OnboardingService();
      await tester.runAsync(() async {
        await Future.wait([
          activities.load(),
          water.load(),
          weight.load(),
          routines.load(),
          steps.load(),
          challenges.load(),
          profile.load(),
          onboarding.load(),
        ]);
      });

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: routines),
            ChangeNotifierProvider.value(value: activities),
            ChangeNotifierProvider.value(value: weight),
            ChangeNotifierProvider.value(value: water),
            ChangeNotifierProvider.value(value: steps),
            ChangeNotifierProvider.value(value: challenges),
            ChangeNotifierProvider.value(value: catalog),
            ChangeNotifierProvider.value(value: profile),
            ChangeNotifierProvider.value(value: onboarding),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            locale: const Locale('es'),
            supportedLocales: const [Locale('es')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const OnboardingGate(),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingFlow), findsNothing);
      expect(find.byType(LoadNotice), findsOneWidget);
      expect(find.text('Continuar sin configurar'), findsOneWidget);

      await tester.tap(find.text('Continuar sin configurar'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeShell), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('e03_onboarding_status'), isNull);
      expect(prefs.getString('e04_onboarding_snapshot'), isNull);
    },
  );

  test(
    'un inicio confirmado prevalece sobre las claves nuevas del perfil',
    () async {
      final store = FailingPreferences.install({});
      addTearDown(store.restore);
      final service = OnboardingService();
      await service.load(recordsLoaded: true);
      expect(await service.begin(), isTrue);
      await const ProfileRepository().save(
        (await const ProfileRepository().load()).copyWith(name: 'Prueba'),
      );
      store.rejectedKeys.add(_snapshotKey);
      expect(
        await service.complete(
          silhouetteStyle: SilhouetteStyle.masculine,
          focusGoals: {OnboardingGoal.strength},
        ),
        isFalse,
      );

      final reopened = OnboardingService();
      await reopened.load();
      expect(reopened.shouldShowOnboarding, isTrue);
      expect(reopened.silhouetteStyle, SilhouetteStyle.neutral);
      expect(reopened.focusGoals, isEmpty);
      expect((await const ProfileRepository().load()).name, 'Prueba');

      store.rejectedKeys.clear();
      expect(
        await reopened.complete(
          silhouetteStyle: SilhouetteStyle.masculine,
          focusGoals: {OnboardingGoal.strength},
        ),
        isTrue,
      );
      await service.load();
      expect(service.status, OnboardingStatus.completed);
      expect(service.silhouetteStyle, SilhouetteStyle.masculine);
      expect(service.focusGoals, {OnboardingGoal.strength});
    },
  );

  testWidgets(
    'Recargar vuelve a intentar persistir el marcador de usuario previo',
    (tester) async {
      final store = FailingPreferences.install({'profile_name': 'Prueba'})
        ..rejectedKeys.add(_snapshotKey);
      addTearDown(store.restore);
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      await pumpApp(tester, db);
      expect(find.byType(LoadNotice), findsOneWidget);
      final service = tester
          .element(find.byType(OnboardingGate))
          .read<OnboardingService>();

      Future<void> retryAndWait() async {
        await tester.runAsync(() async {
          final finished = Completer<void>();
          var started = false;
          void onChange() {
            if (service.isLoading) {
              started = true;
            } else if (started && !finished.isCompleted) {
              finished.complete();
            }
          }

          service.addListener(onChange);
          try {
            await tester.tap(find.text('Recargar'));
            await finished.future.timeout(const Duration(seconds: 5));
          } finally {
            service.removeListener(onChange);
          }
        });
        await tester.pumpAndSettle();
      }

      await retryAndWait();
      expect(find.byType(LoadNotice), findsOneWidget);
      expect(find.byType(HomeShell), findsNothing);
      expect((await store.getAll())[_snapshotKey], isNull);

      store.rejectedKeys.clear();
      await retryAndWait();
      expect(find.byType(HomeShell), findsOneWidget);
      expect((await store.getAll())[_snapshotKey], isNotNull);
    },
  );

  test(
    'la cola espera una escritura fallida antes de aplicar la siguiente',
    () async {
      final store = FailingPreferences.install({});
      addTearDown(store.restore);
      final service = OnboardingService();
      await service.load(recordsLoaded: true);
      final delay = Completer<void>();
      store.delayNextWrite = delay.future;
      final first = service.complete(
        silhouetteStyle: SilhouetteStyle.masculine,
        focusGoals: {OnboardingGoal.strength},
      );
      final second = service.setSilhouetteStyle(SilhouetteStyle.feminine);
      await Future<void>.delayed(Duration.zero);
      expect(store.writes, 1);
      delay.completeError(StateError('fallo de escritura simulado'));
      expect(await first, isFalse);
      expect(await second, isTrue);

      final reopened = OnboardingService();
      await reopened.load();
      expect(reopened.status, OnboardingStatus.pending);
      expect(reopened.silhouetteStyle, SilhouetteStyle.feminine);
      expect(reopened.focusGoals, isEmpty);
    },
  );

  for (final status in [
    OnboardingStatus.completed,
    OnboardingStatus.skipped,
    OnboardingStatus.legacy,
  ]) {
    test(
      'conserva el estado E03 ${status.name} y recupera una edición rechazada',
      () async {
        final store = FailingPreferences.install({
          'e03_onboarding_version': 1,
          'e03_onboarding_status': status.name,
          'e03_silhouette_style': 'feminine',
          'e03_focus_goals': ['active', 'mobility'],
        });
        addTearDown(store.restore);
        final service = OnboardingService();
        await service.load();
        expect(service.status, status);
        expect(service.silhouetteStyle, SilhouetteStyle.feminine);
        expect(service.focusGoals, {
          OnboardingGoal.active,
          OnboardingGoal.mobility,
        });
        expect((await store.getAll())[_snapshotKey], isNull);
        expect(
          await service.setSilhouetteStyle(SilhouetteStyle.neutral),
          isTrue,
        );

        store.rejectedKeys.add(_snapshotKey);
        expect(
          await service.complete(
            silhouetteStyle: SilhouetteStyle.masculine,
            focusGoals: {OnboardingGoal.strength},
          ),
          isFalse,
        );
        final reopened = OnboardingService();
        await reopened.load();
        expect(reopened.status, status);
        expect(reopened.silhouetteStyle, SilhouetteStyle.neutral);
        expect(reopened.focusGoals, {
          OnboardingGoal.active,
          OnboardingGoal.mobility,
        });
        final persisted = await store.getAll();
        expect(persisted['flutter.e03_onboarding_status'], status.name);
        expect(persisted['flutter.e03_silhouette_style'], 'feminine');
      },
    );
  }

  testWidgets(
    'onboarding cumple pautas de contraste, etiquetas y tacto en claro y oscuro',
    (tester) async {
      for (final brightness in [Brightness.light, Brightness.dark]) {
        SharedPreferences.setMockInitialValues({});
        final db = AppDatabase.forTesting();
        await tester.runAsync(() => db.database);

        final semantics = tester.ensureSemantics();
        await pumpApp(
          tester,
          db,
          width: 360,
          scale: 1.3,
          brightness: brightness,
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        await tester.tap(find.text('Comenzar'));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        await tester.drag(find.byType(ListView), const Offset(0, -240));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continuar'));
        await tester.pumpAndSettle();
        expect(find.text('2 de 3'), findsOneWidget);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        await tester.drag(find.byType(ListView), const Offset(0, -240));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continuar'));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        semantics.dispose();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.runAsync(() => db.close());
      }
    },
  );
}

class _DelayedActivityRepository extends ActivityRepository {
  _DelayedActivityRepository(super.db, this._loader);
  final Future<List<Activity>> Function() _loader;

  @override
  Future<List<Activity>> getAll() => _loader();
}

class _FailingActivityRepository extends ActivityRepository {
  _FailingActivityRepository(super.db);
  bool shouldFail = true;

  @override
  Future<List<Activity>> getAll() async {
    if (shouldFail) throw StateError('Error simulado de lectura');
    return super.getAll();
  }
}
