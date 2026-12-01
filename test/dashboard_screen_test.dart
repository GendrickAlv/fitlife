import 'dart:ui' as ui;

import 'package:fitlife/core/constants.dart';
import 'package:fitlife/core/utils/date_utils.dart';
import 'package:fitlife/core/utils/formatters.dart';
import 'package:fitlife/data/models/step_record.dart';
import 'package:fitlife/screens/dashboard/body_silhouette.dart';
import 'package:fitlife/screens/dashboard/dashboard_reading.dart';
import 'package:fitlife/screens/dashboard/metric_selector.dart';
import 'package:fitlife/core/theme/app_theme.dart';
import 'package:fitlife/data/database/app_database.dart';
import 'package:fitlife/data/models/activity.dart';
import 'package:fitlife/data/models/challenge.dart';
import 'package:fitlife/data/models/water_entry.dart';
import 'package:fitlife/data/models/weight_entry.dart';
import 'package:fitlife/data/repositories/activity_repository.dart';
import 'package:fitlife/data/repositories/challenge_repository.dart';
import 'package:fitlife/data/repositories/profile_repository.dart';
import 'package:fitlife/data/repositories/step_repository.dart';
import 'package:fitlife/data/repositories/water_repository.dart';
import 'package:fitlife/data/repositories/weight_repository.dart';
import 'package:fitlife/providers/activity_provider.dart';
import 'package:fitlife/providers/challenge_provider.dart';
import 'package:fitlife/providers/hydration_provider.dart';
import 'package:fitlife/providers/profile_provider.dart';
import 'package:fitlife/providers/step_provider.dart';
import 'package:fitlife/providers/weight_provider.dart';
import 'package:fitlife/screens/dashboard/dashboard_metrics.dart';
import 'package:fitlife/screens/dashboard/dashboard_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Activity _act(DateTime d, {String title = 'Sesión'}) => Activity(
  title: title,
  category: 'Cardio',
  durationMinutes: 30,
  calories: 200,
  date: d,
);

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    await initializeDateFormatting('es');
  });

  group('activeDayStreak', () {
    final today = DateTime(2026, 5, 10, 15);
    test('sin actividades es 0', () {
      expect(activeDayStreak(const [], today: today), 0);
    });

    test('cuenta días consecutivos terminando hoy', () {
      final acts = [
        _act(DateTime(2026, 5, 10, 8)),
        _act(DateTime(2026, 5, 10, 19)),
        _act(DateTime(2026, 5, 9)),
        _act(DateTime(2026, 5, 8)),
        _act(DateTime(2026, 5, 6)),
      ];
      expect(activeDayStreak(acts, today: today), 3);
    });

    test('si hoy no hay actividad, la racha cuenta desde ayer', () {
      final acts = [_act(DateTime(2026, 5, 9)), _act(DateTime(2026, 5, 8))];
      expect(activeDayStreak(acts, today: today), 2);
    });

    test('un hueco de más de un día rompe la racha', () {
      final acts = [_act(DateTime(2026, 5, 8))];
      expect(activeDayStreak(acts, today: today), 0);
    });
  });

  test('greetingForHour', () {
    expect(greetingForHour(8), 'Buenos días');
    expect(greetingForHour(15), 'Buenas tardes');
    expect(greetingForHour(23), 'Buenas noches');
  });

  test('objetivo limita la figura y excluye metas y valores inválidos', () {
    expect(goalFraction(0, 2000), 0);
    expect(goalFraction(1000, 2000), 0.5);
    expect(goalFraction(2000, 2000), 1);
    expect(goalFraction(2500, 2000), 1);
    expect(goalFraction(500, 0), isNull);
    expect(goalFraction(500, double.infinity), isNull);
    expect(goalFraction(double.nan, 2000), isNull);
  });

  test('semana local cruza el mes y termina en domingo', () {
    final week = dashboardWeek(DateTime(2026, 4, 1, 13));
    expect(week, [
      DateTime(2026, 3, 30),
      DateTime(2026, 3, 31),
      for (var day = 1; day <= 5; day++) DateTime(2026, 4, day),
    ]);
  });

  test('el saludo reserva el nombre para el perfil real', () {
    expect(dashboardGreeting(8, '  ${Defaults.profileName}  '), 'Buenos días');
    expect(dashboardGreeting(8, ' '), 'Buenos días');
    expect(dashboardGreeting(8, '  Eva  '), 'Buenos días, Eva');
  });

  group('DashboardScreen', () {
    final now = DateTime(2026, 4, 1, 8, 30);
    final yesterday = DateTime(2026, 3, 31, 8);
    final older = DateTime(2026, 3, 29, 8);
    late AppDatabase db;
    late _WaterRepository waterRepository;
    late HydrationProvider hydration;

    Finder metric(DashboardMetric value) =>
        find.byKey(ValueKey('home-metric-${value.name}'));
    Finder date(DateTime value) =>
        find.byKey(ValueKey('week-day-${DateUtilsX.dayKey(value)}'));
    final quickWater = find.byKey(const ValueKey('home-quick-water'));

    Future<Widget> build({
      bool withData = true,
      bool withName = false,
      double scale = 1,
      bool reduceMotion = false,
      DateTime Function()? clock,
    }) async {
      SharedPreferences.setMockInitialValues({
        'profile_daily_water_ml': 2000,
        'profile_daily_steps': 8000,
        'profile_weekly_workouts': 3,
        if (withName) 'profile_name': 'Eva',
      });
      db = AppDatabase.forTesting();
      await db.database;
      waterRepository = _WaterRepository(db);
      final stepsRepository = StepRepository(db);
      if (withData) {
        await ActivityRepository(db).insert(_act(now, title: 'Carrera test'));
        await ActivityRepository(db).insert(_act(now, title: 'Bicicleta test'));
        await ActivityRepository(db)
            .insert(_act(dashboardWeek(now).first, title: 'Inicio de semana'));
        await ActivityRepository(db)
            .insert(_act(older, title: 'Sesión anterior'));
        await WeightRepository(db)
            .insert(WeightEntry(weightKg: 80, date: older));
        await WeightRepository(db)
            .insert(WeightEntry(weightKg: 78.5, date: now));
        await waterRepository.insert(WaterEntry(amountMl: 1000, date: now));
        await waterRepository.insert(
          WaterEntry(amountMl: 2400, date: yesterday),
        );
        await stepsRepository.upsert(
          StepRecord(day: DateUtilsX.dayKey(now), steps: 5420),
        );
        await stepsRepository.upsert(
          StepRecord(day: DateUtilsX.dayKey(yesterday), steps: 3000),
        );
        await ChallengeRepository(db).insert(
          Challenge(
            title: 'Reto de prueba',
            type: ChallengeType.workouts,
            target: 3,
            weekStart: dashboardWeek(now).first,
            createdAt: now,
          ),
        );
      }
      final activity = ActivityProvider(ActivityRepository(db));
      final weight = WeightProvider(WeightRepository(db));
      hydration = HydrationProvider(waterRepository);
      final steps = StepProvider(stepsRepository, clock: clock ?? () => now);
      final challenges = ChallengeProvider(ChallengeRepository(db));
      final profile = ProfileProvider(const ProfileRepository());
      await Future.wait([
        activity.load(),
        weight.load(),
        hydration.load(),
        steps.load(),
        challenges.load(),
        profile.load(),
      ]);
      return MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: activity),
          ChangeNotifierProvider.value(value: weight),
          ChangeNotifierProvider.value(value: hydration),
          ChangeNotifierProvider.value(value: steps),
          ChangeNotifierProvider.value(value: challenges),
          ChangeNotifierProvider.value(value: profile),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('es'),
          supportedLocales: const [Locale('es')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: reduceMotion,
            ),
            child: child!,
          ),
          home: DashboardScreen(clock: clock ?? () => now),
        ),
      );
    }

    tearDown(() => db.close());

    void phone(WidgetTester tester, {double width = 360}) {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    Future<void> open(
      WidgetTester tester,
      Future<Widget> Function() fixture,
    ) async {
      final app = (await tester.runAsync(fixture))!;
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
    }

    testWidgets('cuatro métricas, semana y resumen con datos a 360 dp', (
      tester,
    ) async {
      phone(tester);
      final semantics = tester.ensureSemantics();
      await open(tester, build);
      expect(find.text('Buenos días'), findsOneWidget);
      expect(find.textContaining(Defaults.profileName), findsNothing);
      expect(find.text('1,0 L / 2,0 L'), findsOneWidget);
      expect(
        tester.widget<BodySilhouette>(find.byType(BodySilhouette)).fraction,
        0.5,
      );

      final todayNode = tester.getSemantics(date(now)).getSemanticsData();
      expect(todayNode.label, contains('miércoles'));
      expect(todayNode.label, contains('actividad registrada'));
      expect(todayNode.flagsCollection.isSelected, ui.Tristate.isTrue);
      final futureNode = tester
          .getSemantics(date(DateTime(2026, 4, 2)))
          .getSemanticsData();
      expect(futureNode.label, contains('fecha futura'));
      expect(futureNode.flagsCollection.isEnabled, ui.Tristate.isFalse);
      expect(tester.getSemantics(metric(DashboardMetric.weight)).label, 'Peso');

      await tester.tap(metric(DashboardMetric.weight));
      await tester.pumpAndSettle();
      expect(find.text('78,5 kg'), findsOneWidget);
      expect(
        tester.widget<BodySilhouette>(find.byType(BodySilhouette)).fraction,
        isNull,
      );
      await tester.tap(metric(DashboardMetric.steps));
      await tester.pumpAndSettle();
      expect(find.text('5.420 / 8.000 pasos'), findsOneWidget);
      await tester.tap(metric(DashboardMetric.workouts));
      await tester.pumpAndSettle();
      expect(find.text('3 / 3 sesiones'), findsOneWidget);
      expect(find.text('Sesiones de la semana'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Reto de prueba'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Reto de prueba'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Carrera test'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Carrera test'), findsOneWidget);
      expect(hydration.entries.length, 2);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });

    testWidgets(
      'fecha anterior conserva métrica y prepara formularios sin escribir',
      (tester) async {
        phone(tester);
        final semantics = tester.ensureSemantics();
        await open(tester, build);
        await tester.tap(date(yesterday));
        await tester.pumpAndSettle();

        expect(
          tester.getSemantics(date(yesterday)).label,
          contains('sin actividad'),
        );
        expect(
          tester
              .getSemantics(date(yesterday))
              .getSemanticsData()
              .flagsCollection
              .isSelected,
          ui.Tristate.isTrue,
        );
        expect(
          tester
              .getSemantics(date(now))
              .getSemanticsData()
              .flagsCollection
              .isSelected,
          ui.Tristate.isFalse,
        );
        expect(find.text('2,4 L / 2,0 L'), findsOneWidget);
        expect(
          tester.widget<BodySilhouette>(find.byType(BodySilhouette)).fraction,
          1,
        );
        expect(find.text('Meta actual'), findsOneWidget);
        expect(quickWater, findsNothing);
        final historical = find.text(
          'Registrar para ${Fmt.shortDay(yesterday)}',
        );
        await tester.scrollUntilVisible(
          historical,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(historical);
        await tester.pumpAndSettle();
        expect(find.text(Fmt.date(yesterday)), findsOneWidget);
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();
        expect(hydration.entries.length, 2);

        await tester.tap(metric(DashboardMetric.steps));
        await tester.pumpAndSettle();
        expect(find.text('3.000 / 8.000 pasos'), findsOneWidget);
        expect(find.text('Ver sensor de hoy'), findsOneWidget);
        await tester.tap(metric(DashboardMetric.weight));
        await tester.pumpAndSettle();
        expect(find.text('80,0 kg'), findsOneWidget);
        expect(find.text('Medido el ${Fmt.date(older)}'), findsOneWidget);
        final returnToToday = find.text('Volver a hoy');
        await tester.scrollUntilVisible(
          returnToToday,
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(returnToToday);
        await tester.pumpAndSettle();
        expect(find.text('78,5 kg'), findsOneWidget);
        semantics.dispose();
      },
    );

    testWidgets('al reanudar cambia hoy y conserva la selección histórica', (
      tester,
    ) async {
      phone(tester);
      var current = now;
      await open(tester, () => build(clock: () => current));
      expect(find.text('1,0 L / 2,0 L'), findsOneWidget);

      void resumeAt(DateTime date) {
        current = date;
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
      }

      resumeAt(DateTime(2026, 4, 2, 8));
      await tester.pumpAndSettle();
      expect(find.text('0,0 L / 2,0 L'), findsOneWidget);
      expect(quickWater, findsOneWidget);
      await tester.tap(date(now));
      await tester.pumpAndSettle();
      expect(find.text('1,0 L / 2,0 L'), findsOneWidget);
      expect(quickWater, findsNothing);

      resumeAt(DateTime(2026, 4, 3, 8));
      await tester.pumpAndSettle();
      expect(find.text('1,0 L / 2,0 L'), findsOneWidget);
      expect(find.text('Volver a hoy'), findsOneWidget);
      expect(quickWater, findsNothing);
    });

    testWidgets('el atajo solo registra 250 ml con dos pulsaciones rápidas', (
      tester,
    ) async {
      phone(tester);
      await open(tester, () => build(withData: false));
      expect(hydration.totalForDay(now), 0);
      expect(find.text('0,0 L / 2,0 L'), findsOneWidget);
      await tester.ensureVisible(quickWater);
      final save =
          tester.widget<OutlinedButton>(quickWater).onPressed!
              as Future<void> Function();
      await tester.runAsync(() async {
        final firstTap = save();
        await save();
        await firstTap;
      });
      await tester.pumpAndSettle();
      expect(hydration.error, isNull);
      expect(hydration.totalForDay(now), 250);
      expect(hydration.entries, hasLength(1));
      expect(find.text('+250 ml de agua registrados'), findsOneWidget);
      await tester.ensureVisible(find.text('Crear desafío'));
      expect(find.text('Crear desafío'), findsOneWidget);
    });

    testWidgets(
      'si se guardó pero falló la lectura, recargar no repite el alta',
      (tester) async {
        phone(tester);
        await open(tester, () => build(withData: false));
        waterRepository.failReadAfterInsert = true;
        await tester.ensureVisible(quickWater);
        final save =
            tester.widget<OutlinedButton>(quickWater).onPressed!
                as Future<void> Function();
        await tester.runAsync(save);
        await tester.pumpAndSettle();
        expect(find.textContaining('No se pudo confirmar'), findsOneWidget);
        expect(find.text('+250 ml de agua registrados'), findsNothing);
        expect(tester.widget<OutlinedButton>(quickWater).onPressed, isNull);
        final reload =
            tester
                    .widget<TextButton>(
                      find.widgetWithText(TextButton, 'Recargar'),
                    )
                    .onPressed!
                as Future<void> Function();
        await tester.runAsync(reload);
        await tester.pumpAndSettle();
        expect(hydration.totalForDay(now), 250);
        expect(hydration.entries, hasLength(1));
        expect(tester.widget<OutlinedButton>(quickWater).onPressed, isNotNull);
      },
    );

    testWidgets('320 dp, texto a 200%, nombre real y movimiento reducido', (
      tester,
    ) async {
      phone(tester, width: 320);
      final semantics = tester.ensureSemantics();
      await open(
        tester,
        () => build(withName: true, scale: 2, reduceMotion: true),
      );
      expect(find.text('Buenos días, Eva'), findsOneWidget);
      final selector = find.byType(MetricSelector);
      await tester.scrollUntilVisible(
        selector,
        180,
        scrollable: find.byType(Scrollable).first,
      );
      for (final value in DashboardMetric.values) {
        final target = metric(value);
        expect(tester.getSize(target).width, greaterThanOrEqualTo(48));
        expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
        await tester.tap(target);
        await tester.pump();
        expect(
          tester
              .getSemantics(target)
              .getSemanticsData()
              .flagsCollection
              .isSelected,
          ui.Tristate.isTrue,
        );
        final switches = tester.widgetList<TweenAnimationBuilder<double>>(
          find.descendant(
            of: selector,
            matching: find.byWidgetPredicate(
              (widget) => widget is TweenAnimationBuilder<double>,
            ),
          ),
        );
        expect(switches, hasLength(4));
        expect(
          switches.map((widget) => widget.duration),
          everyElement(Duration.zero),
        );
        expect(tester.takeException(), isNull);
      }
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });

    testWidgets(
      'calendario muestra L M W J V S D con semántica completa en español',
      (tester) async {
        phone(tester);
        final semantics = tester.ensureSemantics();
        await open(tester, build);
        for (final initial in ['L', 'M', 'W', 'J', 'V', 'S', 'D']) {
          expect(find.text(initial), findsOneWidget);
        }
        final wednesday = dashboardWeek(now)[2];
        final label = tester.getSemantics(date(wednesday)).label;
        expect(label, contains('miércoles'));
        semantics.dispose();
      },
    );

    testWidgets(
      'selectores mantienen altura uniforme a escala 100%, 130% y 200%',
      (tester) async {
        for (final scale in [1.0, 1.3, 2.0]) {
          phone(tester);
          await open(tester, () => build(scale: scale, reduceMotion: true));
          final selector = find.byType(MetricSelector);
          await tester.scrollUntilVisible(
            selector,
            180,
            scrollable: find.byType(Scrollable).first,
          );
          for (final active in DashboardMetric.values) {
            await tester.tap(metric(active));
            await tester.pump();
            final heights = [
              for (final value in DashboardMetric.values)
                tester.getSize(metric(value)).height,
            ];
            expect(heights.toSet(), hasLength(1));
            expect(heights.first, greaterThanOrEqualTo(48));
            expect(tester.takeException(), isNull);
          }
        }
      },
    );

    testWidgets(
      'sincroniza hoy al cambiar de día y muestra agua y peso registrados sin reiniciar',
      (tester) async {
        phone(tester);
        var current = DateTime(2026, 11, 27, 10);
        SharedPreferences.setMockInitialValues({});
        final localDb = AppDatabase.forTesting();
        addTearDown(localDb.close);
        final water = HydrationProvider(WaterRepository(localDb));
        final weight = WeightProvider(WeightRepository(localDb));
        final activities = ActivityProvider(ActivityRepository(localDb));
        final steps = StepProvider(StepRepository(localDb));
        final challenges = ChallengeProvider(ChallengeRepository(localDb));
        final profile = ProfileProvider(const ProfileRepository());
        await tester.runAsync(() async {
          await localDb.database;
          await Future.wait([
            water.load(),
            weight.load(),
            activities.load(),
            steps.load(),
            challenges.load(),
            profile.load(),
          ]);
        });
        Widget wrap(bool isActive) => MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: activities),
            ChangeNotifierProvider.value(value: water),
            ChangeNotifierProvider.value(value: weight),
            ChangeNotifierProvider.value(value: steps),
            ChangeNotifierProvider.value(value: challenges),
            ChangeNotifierProvider.value(value: profile),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            locale: const Locale('es'),
            supportedLocales: const [Locale('es')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: DashboardScreen(isActive: isActive, clock: () => current),
          ),
        );

        await tester.pumpWidget(wrap(true));
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.textContaining('27 de noviembre'), findsOneWidget);
        expect(find.text('0,0 L / 2,5 L'), findsOneWidget);

        // El usuario cambia a otra pestaña, avanza al domingo 29 y registra agua y peso.
        await tester.pumpWidget(wrap(false));
        current = DateTime(2026, 11, 29, 12);
        await tester.runAsync(() async {
          await water.add(WaterEntry(amountMl: 500, date: current));
          await weight.add(WeightEntry(weightKg: 71.5, date: current));
        });

        // Al volver a la pestaña Hoy, actualiza la fecha y refleja ambos registros.
        await tester.pumpWidget(wrap(true));
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.textContaining('29 de noviembre'), findsOneWidget);
        expect(find.text('0,5 L / 2,5 L'), findsOneWidget);

        await tester.ensureVisible(metric(DashboardMetric.weight));
        await tester.tap(metric(DashboardMetric.weight));
        await tester.pumpAndSettle();
        expect(find.text('71,5 kg'), findsOneWidget);
      },
    );
  });
}

class _WaterRepository extends WaterRepository {
  _WaterRepository(super.db);

  bool failReadAfterInsert = false;
  bool _failNextRead = false;

  @override
  Future<int> insert(WaterEntry entry) async {
    final id = await super.insert(entry);
    _failNextRead = failReadAfterInsert;
    return id;
  }

  @override
  Future<List<WaterEntry>> getAll() {
    if (_failNextRead) {
      _failNextRead = false;
      return Future.error(StateError('Fallo en la lectura de prueba'));
    }
    return super.getAll();
  }
}
