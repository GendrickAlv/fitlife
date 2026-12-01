import 'package:fitlife/app.dart';
import 'package:fitlife/data/database/app_database.dart';
import 'package:fitlife/data/repositories/profile_repository.dart';
import 'package:fitlife/features/wellness/wellness.dart';
import 'package:fitlife/screens/challenges/challenge_form_screen.dart';
import 'package:fitlife/screens/challenges/challenges_screen.dart';
import 'package:fitlife/screens/dashboard/compact_wellness_tip_card.dart';
import 'package:fitlife/screens/dashboard/dashboard_screen.dart';
import 'package:fitlife/screens/dashboard/week_strip.dart';
import 'package:fitlife/screens/history/activity_form_screen.dart';
import 'package:fitlife/screens/hydration/hydration_screen.dart';
import 'package:fitlife/screens/routines/routine_form_screen.dart';
import 'package:fitlife/screens/sensors/step_counter_screen.dart';
import 'package:fitlife/screens/settings/settings_screen.dart';
import 'package:fitlife/screens/weight/weight_form_screen.dart';
import 'package:fitlife/screens/weight/weight_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Finder destination(String label) =>
    find.widgetWithText(NavigationDestination, label);
Finder action<T extends Widget>(String label) => find
    .ancestor(
      of: find.text(label),
      matching: find.byWidgetPredicate((widget) => widget is T),
    )
    .hitTestable();

Future<void> openApp(
  WidgetTester tester, {
  bool seed = false,
  String theme = 'light',
}) async {
  SharedPreferences.setMockInitialValues({'profile_theme_mode': theme});
  final db = AppDatabase.forTesting(seed: seed);
  addTearDown(db.close);
  await tester.runAsync(() async {
    await db.database;
    await tester.pumpWidget(FitLifeApp(database: db));
    // Las respuestas de SQLite FFI requieren tiempo real.
    await Future<void>.delayed(const Duration(milliseconds: 250));
  });
  await tester.pumpAndSettle();
}

Future<void> tapAndSettle(WidgetTester tester, Finder target) async {
  await tester.runAsync(() async {
    await tester.tap(target);
    await tester.pump();
    await Future<void>.delayed(const Duration(milliseconds: 40));
  });
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Future<void> back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    await initializeDateFormatting('es');
  });

  for (final (brightness, width, scale) in [
    (Brightness.light, 360.0, 1.3),
    (Brightness.dark, 320.0, 2.0),
  ]) {
    testWidgets(
      'Hoy abre Bienestar y el consejo destacado en ${brightness.name}',
      (tester) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final semantics = tester.ensureSemantics();
        try {
          await openApp(tester, theme: brightness.name);

          final home = find.byType(DashboardScreen);
          final homeScroll = find
              .descendant(of: home, matching: find.byType(Scrollable))
              .first;
          final homeCardFinder = find.byType(CompactWellnessTipCard);
          final catalogCardType = find.byType(FeaturedWellnessCard);
          final catalogAction = find.widgetWithText(TextButton, 'Ver todos');
          expect(homeCardFinder, findsOneWidget);
          expect(catalogCardType, findsNothing);
          final cardTopBeforeScroll = tester.getTopLeft(homeCardFinder).dy;
          if (find.byType(WeekStrip).evaluate().isNotEmpty) {
            expect(
              cardTopBeforeScroll,
              lessThan(tester.getTopLeft(find.byType(WeekStrip)).dy),
            );
          } else {
            await tester.scrollUntilVisible(
              find.byType(WeekStrip),
              150,
              scrollable: homeScroll,
            );
            await tester.pumpAndSettle();
            expect(find.byType(WeekStrip), findsOneWidget);
            await tester.scrollUntilVisible(
              homeCardFinder,
              -150,
              scrollable: homeScroll,
            );
            await tester.pumpAndSettle();
          }
          expect(
            tester.getSize(catalogAction).height,
            greaterThanOrEqualTo(48),
          );
          expect(tester.getSemantics(catalogAction).label, 'Ver todos');
          final dailyTip = WellnessCatalog.featuredTipForDate()!;
          await tapAndSettle(tester, catalogAction);
          final catalog = find.byType(WellnessCatalogScreen);
          final catalogCard = find.descendant(
            of: catalog,
            matching: catalogCardType,
          );
          expect(
            tester.widget<FeaturedWellnessCard>(catalogCard).tip.id,
            dailyTip.id,
          );
          expect(Theme.of(tester.element(catalog)).brightness, brightness);
          await back(tester);

          final homeCard = tester.widget<CompactWellnessTipCard>(
            homeCardFinder,
          );
          expect(homeCard.tip.id, dailyTip.id);
          expect(
            Theme.of(tester.element(homeCardFinder)).brightness,
            brightness,
          );
          final cardAction = find.byKey(
            const ValueKey('compact_wellness_tip_action'),
          );
          expect(tester.getSize(cardAction).height, greaterThanOrEqualTo(48));
          expect(
            tester.getSemantics(cardAction).label,
            contains(dailyTip.title),
          );

          final cardTitle = find.descendant(
            of: homeCardFinder,
            matching: find.text(dailyTip.title),
          );
          await tester.ensureVisible(cardTitle);
          await tester.pumpAndSettle();
          await tapAndSettle(tester, cardTitle.hitTestable());
          final detail = find.byType(WellnessTipDetailScreen);
          expect(
            tester.widget<WellnessTipDetailScreen>(detail).tip.id,
            dailyTip.id,
          );
          expect(find.text(dailyTip.title), findsOneWidget);
          expect(Theme.of(tester.element(detail)).brightness, brightness);
          await back(tester);

          expect(home, findsOneWidget);
          expect(find.byType(NavigationDestination), findsNWidgets(4));
        } finally {
          semantics.dispose();
        }
      },
    );
  }

  testWidgets('cuatro destinos, rutas secundarias y retorno con filtros', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openApp(tester, seed: true);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
    for (final label in ['Hoy', 'Entrenar', 'Registro', 'Progreso']) {
      expect(destination(label), findsOneWidget);
    }
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            (widget.image as AssetImage).assetName.endsWith(
              'horizontal_light.png',
            ),
      ),
      findsOneWidget,
    );
    final home = find.byType(DashboardScreen);
    await tester.scrollUntilVisible(
      find.descendant(of: home, matching: find.text('Registrar actividad')),
      150,
      scrollable: find
          .descendant(of: home, matching: find.byType(Scrollable))
          .first,
    );
    await tapAndSettle(tester, action<FilledButton>('Registrar actividad'));
    expect(find.byType(ActivityFormScreen), findsOneWidget);
    await back(tester);

    await tapAndSettle(tester, destination('Entrenar'));
    await tester.enterText(
      find.byType(TextField).hitTestable(),
      'búsqueda de prueba',
    );
    tester.testTextInput.hide();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final favorites = find.widgetWithText(FilterChip, 'Favoritas');
    await tapAndSettle(tester, favorites);
    expect(tester.widget<FilterChip>(favorites).selected, isTrue);
    await tapAndSettle(tester, destination('Registro'));
    await tapAndSettle(tester, action<TextButton>('Peso'));
    expect(find.byType(WeightScreen), findsOneWidget);
    await back(tester);
    await tapAndSettle(tester, action<TextButton>('Agua'));
    expect(find.byType(HydrationScreen), findsOneWidget);
    await back(tester);

    await tapAndSettle(tester, destination('Progreso'));
    await tapAndSettle(tester, action<TextButton>('Ver retos'));
    expect(find.byType(ChallengesScreen), findsOneWidget);
    await back(tester);
    await tapAndSettle(tester, action<TextButton>('Ver pasos'));
    expect(find.byType(StepCounterScreen), findsOneWidget);
    await back(tester);
    await tapAndSettle(tester, destination('Entrenar'));
    expect(tester.widget<FilterChip>(favorites).selected, isTrue);
    expect(find.text('búsqueda de prueba'), findsOneWidget);
    await tapAndSettle(tester, destination('Hoy'));
    await tester.scrollUntilVisible(
      find.text('Perfil y ajustes'),
      -180,
      scrollable: find
          .descendant(of: home, matching: find.byType(Scrollable))
          .first,
    );
    await tapAndSettle(tester, action<TextButton>('Perfil y ajustes'));
    expect(find.byType(SettingsScreen), findsOneWidget);

    final settingsScroll = find
        .descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Sensor de pasos'),
      300,
      scrollable: settingsScroll,
    );
    await tapAndSettle(tester, action<ListTile>('Sensor de pasos'));
    expect(find.byType(StepCounterScreen), findsOneWidget);
    await back(tester);
    await tester.scrollUntilVisible(
      find.text('Acerca de FitLife'),
      150,
      scrollable: settingsScroll,
    );
    await tapAndSettle(tester, action<ListTile>('Acerca de FitLife'));
    expect(find.byType(AboutDialog), findsOneWidget);
    await back(tester);
    final dark = find.widgetWithText(ChoiceChip, 'Oscuro');
    await tester.ensureVisible(dark);
    await tester.runAsync(() async {
      await tester.tap(dark);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    final stored = await tester.runAsync(const ProfileRepository().load);
    expect(stored?.themeMode, ThemeMode.dark);
    await back(tester);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            (widget.image as AssetImage).assetName.endsWith(
              'horizontal_dark.png',
            ),
      ),
      findsOneWidget,
    );
  });

  for (final (width, scale, theme) in [
    (360.0, 1.0, 'dark'),
    (360.0, 1.3, 'light'),
    (360.0, 1.3, 'dark'),
    (320.0, 2.0, 'light'),
    (320.0, 2.0, 'dark'),
    (600.0, 2.0, 'dark'),
  ]) {
    testWidgets('rutas y formularios a $width dp, escala $scale, $theme', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openApp(tester, theme: theme);
      for (final label in ['Hoy', 'Entrenar', 'Registro', 'Progreso']) {
        await tapAndSettle(tester, destination(label));
      }
      await tapAndSettle(tester, action<TextButton>('Ver retos'));
      await tapAndSettle(tester, action<FilledButton>('Nuevo desafío'));
      expect(find.byType(ChallengeFormScreen), findsOneWidget);
      await back(tester);
      await back(tester);
      await tapAndSettle(tester, action<TextButton>('Ver pasos'));
      await back(tester);
      await tapAndSettle(tester, destination('Registro'));
      await tapAndSettle(tester, action<TextButton>('Agua'));
      await back(tester);
      await tapAndSettle(tester, action<TextButton>('Peso'));
      await tapAndSettle(tester, action<FilledButton>('Registrar peso'));
      expect(find.byType(WeightFormScreen), findsOneWidget);
      await back(tester);
      await back(tester);
      await tapAndSettle(tester, destination('Entrenar'));
      await tapAndSettle(tester, action<FilledButton>('Nueva rutina'));
      expect(find.byType(RoutineFormScreen), findsOneWidget);
      await back(tester);
      await tapAndSettle(tester, destination('Hoy'));
      await tapAndSettle(tester, action<TextButton>('Perfil y ajustes'));
      expect(find.byType(SettingsScreen), findsOneWidget);
      await back(tester);
    });
  }
}
