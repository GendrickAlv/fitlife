import 'package:fitlife/app.dart';
import 'package:fitlife/data/database/app_database.dart';
import 'package:fitlife/data/models/activity.dart';
import 'package:fitlife/data/models/water_entry.dart';
import 'package:fitlife/data/models/weight_entry.dart';
import 'package:fitlife/data/repositories/activity_repository.dart';
import 'package:fitlife/data/repositories/water_repository.dart';
import 'package:fitlife/data/repositories/weight_repository.dart';
import 'package:fitlife/screens/onboarding/onboarding_flow.dart';
import 'package:fitlife/screens/shell/home_shell.dart';
import 'package:fitlife/services/onboarding_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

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
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('e03_onboarding_status'), 'skipped');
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
      expect(prefs.getString('e03_onboarding_status'), 'completed');
      expect(
        prefs.getString('e03_silhouette_style'),
        SilhouetteStyle.feminine.name,
      );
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
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('e03_onboarding_status'), 'legacy');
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
}
