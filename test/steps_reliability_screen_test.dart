import 'dart:async';

import 'package:fitlife/data/database/app_database.dart';
import 'package:fitlife/data/repositories/profile_repository.dart';
import 'package:fitlife/data/repositories/step_repository.dart';
import 'package:fitlife/providers/profile_provider.dart';
import 'package:fitlife/providers/step_provider.dart';
import 'package:fitlife/screens/sensors/step_counter_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Repositorio cuya escritura siempre falla, sin tocar SQLite.
class _FailingRepository extends StepRepository {
  _FailingRepository(super.db);

  @override
  Future<void> addSteps(String dayKey, int delta) async =>
      throw StateError('fallo inyectado');
}

void main() {
  late AppDatabase db;

  setUpAll(() async {
    sqfliteFfiInit();
    await initializeDateFormatting('es');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting();
    await db.database;
  });

  tearDown(() => db.close());

  Widget wrap(StepProvider steps) => MultiProvider(
    providers: [
      ChangeNotifierProvider<StepProvider>.value(value: steps),
      ChangeNotifierProvider<ProfileProvider>.value(
        value: ProfileProvider(const ProfileRepository()),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('es')],
      home: const StepCounterScreen(),
    ),
  );

  testWidgets(
    'el diálogo manual avisa solo si el conteo automático está activo',
    (tester) async {
      final controller = StreamController<({double x, double y, double z})>();
      final steps = StepProvider(
        StepRepository(db),
        accelerometer: () => controller.stream,
      );
      await tester.pumpWidget(wrap(steps));
      await tester.pump();

      // Sin conteo: sin aviso.
      await tester.tap(find.text('Agregar pasos'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('conteo automático está activo'),
        findsNothing,
      );
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      // Con conteo: aviso para no sumar dos veces los mismos pasos.
      await tester.tap(find.text('Iniciar conteo'));
      await tester.pump();
      expect(steps.isTracking, isTrue);
      await tester.tap(find.text('Agregar pasos'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('conteo automático está activo'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Detener conteo'));
      await tester.pump();
      await tester.runAsync(() => controller.close());
      expect(steps.isTracking, isFalse);
    },
  );

  testWidgets('si no se pudo guardar, avisa y no suma ningún paso', (
    tester,
  ) async {
    final steps = StepProvider(_FailingRepository(db));
    await tester.pumpWidget(wrap(steps));
    await tester.pump();

    await tester.tap(find.text('Agregar pasos'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '40');
    await tester.tap(find.text('Agregar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('No se agregó ningún paso'), findsOneWidget);
    expect(find.textContaining('40 pasos agregados'), findsNothing);
    expect(steps.todaySteps, 0);
  });
}
