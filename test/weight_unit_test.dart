import 'package:fitlife/core/theme/app_theme.dart';
import 'package:fitlife/core/utils/weight_unit.dart';
import 'package:fitlife/data/database/app_database.dart';
import 'package:fitlife/data/models/routine.dart';
import 'package:fitlife/data/models/user_profile.dart';
import 'package:fitlife/data/models/weight_entry.dart';
import 'package:fitlife/data/repositories/activity_repository.dart';
import 'package:fitlife/data/repositories/profile_repository.dart';
import 'package:fitlife/data/repositories/water_repository.dart';
import 'package:fitlife/data/repositories/weight_repository.dart';
import 'package:fitlife/providers/activity_provider.dart';
import 'package:fitlife/providers/hydration_provider.dart';
import 'package:fitlife/providers/profile_provider.dart';
import 'package:fitlife/providers/weight_provider.dart';
import 'package:fitlife/providers/weight_unit_provider.dart';
import 'package:fitlife/screens/routines/exercise_sheet.dart';
import 'package:fitlife/screens/routines/routine_form_screen.dart';
import 'package:fitlife/screens/settings/settings_screen.dart';
import 'package:fitlife/screens/stats/stats_screen.dart';
import 'package:fitlife/screens/weight/weight_form_screen.dart';
import 'package:fitlife/screens/weight/weight_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'support/failing_preferences.dart';

class _FailingWeightUnitStore implements WeightUnitStore {
  _FailingWeightUnitStore({this.throwOnWrite = false});

  final bool throwOnWrite;
  String? stored;

  @override
  Future<String?> getString(String key) async => stored;

  @override
  Future<bool> setString(String key, String value) async {
    if (throwOnWrite) throw StateError('disk full');
    return false;
  }
}

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    await initializeDateFormatting('es');
  });

  group('WeightUnits utilidades puras', () {
    test('conversiones exactas kg <-> lb e ida y vuelta sin deriva', () {
      final lb75 = WeightUnits.kgToDisplay(75.0, WeightUnit.lb);
      expect(lb75, closeTo(165.3467, 1e-4));
      expect(WeightUnits.formatWeight(75.0, WeightUnit.lb), '165,3 lb');
      expect(WeightUnits.formatWeight(75.0, WeightUnit.kg), '75,0 kg');

      final kg150 = WeightUnits.displayToKg(150.0, WeightUnit.lb);
      expect(kg150, closeTo(68.0388555, 1e-7));

      // Ida y vuelta exacta en doble precisión.
      final roundTrip = WeightUnits.displayToKg(
        WeightUnits.kgToDisplay(72.3456, WeightUnit.lb),
        WeightUnit.lb,
      );
      expect(roundTrip, closeTo(72.3456, 1e-12));
    });

    test('validación de límites, carga opcional 0 y valores no finitos', () {
      final bodyLb = WeightUnits.validator(
        unit: WeightUnit.lb,
        minKg: 20,
        maxKg: 400,
      );
      expect(bodyLb('165,3'), isNull);
      expect(bodyLb('165.3'), isNull);
      expect(bodyLb('44'), contains('lb')); // 44 lb < 20 kg
      expect(bodyLb('900'), contains('lb')); // 900 lb > 400 kg
      expect(bodyLb('NaN'), 'Número no válido');
      expect(bodyLb('Infinity'), 'Número no válido');
      expect(bodyLb(''), 'Introduce un número');

      final loadLb = WeightUnits.validator(
        unit: WeightUnit.lb,
        minKg: 0,
        maxKg: 500,
        optional: true,
      );
      expect(loadLb(''), isNull);
      expect(loadLb('0'), isNull);
      expect(loadLb('-1'), contains('lb'));
      expect(loadLb('1200'), contains('lb'));
    });

    test(
      'resolveCanonicalKg preserva el valor exacto si no se edita el texto',
      () {
        const original = 75.0;
        final formatted = WeightUnits.formatInput(original, WeightUnit.lb);
        expect(formatted, '165,3');
        final resolved = WeightUnits.resolveCanonicalKg(
          rawText: formatted,
          unit: WeightUnit.lb,
          originalKg: original,
          initialFormatted: formatted,
        );
        expect(resolved, 75.0);
      },
    );
  });

  group('WeightUnitProvider persistencia y errores', () {
    test(
      'un rechazo de plataforma no deja una unidad fantasma en la caché',
      () async {
        final platform = FailingPreferences.install({
          WeightUnitProvider.storageKey: 'kg',
        })..rejectedKeys.add('flutter.${WeightUnitProvider.storageKey}');
        addTearDown(platform.restore);
        final provider = WeightUnitProvider();
        await provider.load();
        expect(await provider.setUnit(WeightUnit.lb), isFalse);
        expect(provider.unit, WeightUnit.kg);
        expect(
          (await SharedPreferences.getInstance()).getString(
            WeightUnitProvider.storageKey,
          ),
          'kg',
        );
        final reopened = WeightUnitProvider();
        await reopened.load();
        expect(reopened.unit, WeightUnit.kg);
      },
    );

    test(
      'usuario existente sin preferencia inicia en kg y persiste lb',
      () async {
        SharedPreferences.setMockInitialValues({});
        final provider = WeightUnitProvider();
        await provider.load();
        expect(provider.unit, WeightUnit.kg);

        final ok = await provider.setUnit(WeightUnit.lb);
        expect(ok, isTrue);
        expect(provider.unit, WeightUnit.lb);

        // Simular reinicio con nueva instancia.
        final restarted = WeightUnitProvider();
        await restarted.load();
        expect(restarted.unit, WeightUnit.lb);
      },
    );

    test(
      'no confirma el cambio si el guardado devuelve false o falla',
      () async {
        final falseProvider = WeightUnitProvider(
          store: _FailingWeightUnitStore(),
        );
        expect(await falseProvider.setUnit(WeightUnit.lb), isFalse);
        expect(falseProvider.unit, WeightUnit.kg);
        expect(falseProvider.error, isNotNull);

        final throwProvider = WeightUnitProvider(
          store: _FailingWeightUnitStore(throwOnWrite: true),
        );
        expect(await throwProvider.setUnit(WeightUnit.lb), isFalse);
        expect(throwProvider.unit, WeightUnit.kg);
        expect(throwProvider.error, isNotNull);
      },
    );
  });

  group('Integración UI kg/lb', () {
    testWidgets(
      'SettingsScreen cambia unidad, convierte meta y conserva valor canónico sin editar',
      (tester) async {
        tester.view.physicalSize = const Size(390 * 3, 1200 * 3);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({});
        const profileRepo = ProfileRepository();
        await profileRepo.save(
          const UserProfile(name: 'Ana', heightCm: 170, goalWeightKg: 75.0),
        );
        final profile = ProfileProvider(profileRepo);
        await profile.load();
        final weightUnit = WeightUnitProvider();
        await weightUnit.load();

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: profile),
              ChangeNotifierProvider.value(value: weightUnit),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const SettingsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Unidad de peso'), findsOneWidget);
        await tester.ensureVisible(
          find.byKey(const ValueKey('weight_unit_lb')),
        );
        await tester.tap(find.byKey(const ValueKey('weight_unit_lb')));
        await tester.pumpAndSettle();

        expect(weightUnit.unit, WeightUnit.lb);
        final goalField = tester.widget<TextFormField>(
          find.byKey(const ValueKey('goal_weight_field')),
        );
        expect(goalField.controller?.text, '165,3');

        // Guardar sin editar el peso objetivo conserva exactamente 75.0 kg.
        await tester.ensureVisible(find.text('Guardar'));
        await tester.tap(find.text('Guardar'));
        await tester.pumpAndSettle();

        expect(profile.profile.goalWeightKg, 75.0);

        final kg = find.byKey(const ValueKey('weight_unit_kg'));
        final lb = find.byKey(const ValueKey('weight_unit_lb'));
        final goal = find.byKey(const ValueKey('goal_weight_field'));
        Future<void> tapVisible(Finder finder) async {
          await tester.ensureVisible(finder);
          await tester.tap(finder);
          await tester.pumpAndSettle();
        }

        await tapVisible(kg);
        await tester.ensureVisible(goal);
        await tester.enterText(goal, '75,001');
        for (final chip in [lb, kg, lb]) {
          await tapVisible(chip);
        }
        expect(tester.widget<TextFormField>(goal).controller!.text, '165,3');
        await tapVisible(find.text('Guardar'));
        final prefs = await SharedPreferences.getInstance();
        await prefs.reload();
        expect((await profileRepo.load()).goalWeightKg, 75.001);

        await tester.ensureVisible(goal);
        await tester.enterText(goal, '165,3,1');
        await tapVisible(kg);
        expect(weightUnit.unit, WeightUnit.lb);
        expect(tester.widget<TextFormField>(goal).controller!.text, '165,3,1');
      },
    );

    testWidgets(
      'WeightScreen, WeightFormScreen y StatsScreen muestran lb, preservan IMC y guardan kg canónico',
      (tester) async {
        tester.view.physicalSize = const Size(390 * 3, 1200 * 3);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({
          WeightUnitProvider.storageKey: 'lb',
        });
        final db = AppDatabase.forTesting();
        await tester.runAsync(() => db.database);
        addTearDown(() async => tester.runAsync(db.close));

        final now = DateTime.now();
        final weightRepo = WeightRepository(db);
        await tester.runAsync(
          () => weightRepo.insert(
            WeightEntry(
              weightKg: 75.0,
              date: DateTime(now.year, now.month, now.day - 2),
            ),
          ),
        );
        await tester.runAsync(
          () => weightRepo.insert(WeightEntry(weightKg: 74.0, date: now)),
        );

        const profileRepo = ProfileRepository();
        await profileRepo.save(
          const UserProfile(name: 'Ana', heightCm: 170, goalWeightKg: 70.0),
        );
        final profile = ProfileProvider(profileRepo);
        final weight = WeightProvider(weightRepo);
        final activities = ActivityProvider(ActivityRepository(db));
        final hydration = HydrationProvider(WaterRepository(db));
        final weightUnit = WeightUnitProvider();
        await tester.runAsync(
          () => Future.wait([
            profile.load(),
            weight.load(),
            activities.load(),
            hydration.load(),
            weightUnit.load(),
          ]),
        );

        // IMC es idéntico porque se calcula en kg canónicos: 74 / (1.7^2) = 25.6.
        final bmi = weight.bmi(profile.profile.heightCm)!;
        expect(bmi, closeTo(25.6055, 1e-3));

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: profile),
              ChangeNotifierProvider.value(value: weight),
              ChangeNotifierProvider.value(value: weightUnit),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const WeightScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('163,1 lb'), findsWidgets);
        expect(find.textContaining('Mediciones en lb'), findsOneWidget);
        expect(find.textContaining('IMC · 25,6'), findsOneWidget);

        // Alta de peso en lb (150 lb -> 68.0388555 kg en SQLite).
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: weight),
              ChangeNotifierProvider.value(value: weightUnit),
            ],
            child: MaterialApp(
              key: UniqueKey(),
              theme: AppTheme.light,
              home: const WeightFormScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('lb'), findsOneWidget);
        await tester.enterText(find.byKey(const Key('weightField')), '150');
        await tester.tap(find.text('Guardar'));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump();

        final stored = (await tester.runAsync(weightRepo.getAll))!;
        expect(stored.first.weightKg, closeTo(68.0388555, 1e-6));

        // StatsScreen pestaña Peso muestra lb.
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: profile),
              ChangeNotifierProvider.value(value: weight),
              ChangeNotifierProvider.value(value: activities),
              ChangeNotifierProvider.value(value: hydration),
              ChangeNotifierProvider.value(value: weightUnit),
            ],
            child: MaterialApp(
              key: UniqueKey(),
              theme: AppTheme.light,
              home: const StatsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Peso'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Valores en lb'), findsOneWidget);
        expect(find.text('150,0 lb'), findsWidgets);
      },
    );

    testWidgets(
      'ExerciseSheet y exerciseSummary convierten carga en lb y conservan valor canónico sin editar',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          WeightUnitProvider.storageKey: 'lb',
        });
        final weightUnit = WeightUnitProvider();
        await weightUnit.load();

        const ex = Exercise(
          name: 'Press banca',
          sets: 3,
          reps: 10,
          weightKg: 20.0,
        );
        expect(exerciseSummary(ex, unit: WeightUnit.lb), '3 x 10 · 44,09 lb');

        Exercise? result;
        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: weightUnit,
            child: MaterialApp(
              theme: AppTheme.light,
              home: Scaffold(
                body: Builder(
                  builder: (context) => FilledButton(
                    onPressed: () async {
                      result = await showModalBottomSheet<Exercise>(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => const ExerciseSheet(exercise: ex),
                      );
                    },
                    child: const Text('Abrir'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Abrir'));
        await tester.pumpAndSettle();

        expect(find.text('Peso (lb)'), findsOneWidget);
        // Guardar sin tocar el campo de peso debe devolver exactamente 20.0 kg.
        await tester.tap(find.text('Guardar'));
        await tester.pumpAndSettle();

        expect(result?.weightKg, 20.0);
      },
    );
  });
}
