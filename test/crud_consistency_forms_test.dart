import 'dart:async';

import 'package:fitlife/data/database/app_database.dart';
import 'package:fitlife/data/models/water_entry.dart';
import 'package:fitlife/data/repositories/profile_repository.dart';
import 'package:fitlife/data/repositories/water_repository.dart';
import 'package:fitlife/providers/hydration_provider.dart';
import 'package:fitlife/providers/profile_provider.dart';
import 'package:fitlife/screens/hydration/water_form_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Guarda bien, pero la primera lectura posterior falla (D-10).
class _ReadFailsAfterInsert extends WaterRepository {
  _ReadFailsAfterInsert(super.db);

  bool _failNextRead = false;

  @override
  Future<int> insert(WaterEntry entry) async {
    final id = await super.insert(entry);
    _failNextRead = true;
    return id;
  }

  @override
  Future<List<WaterEntry>> getAll() {
    if (_failNextRead) {
      _failNextRead = false;
      return Future.error(StateError('fallo de lectura simulado'));
    }
    return super.getAll();
  }
}

/// La escritura falla antes de tocar la base de datos.
class _WriteFails extends WaterRepository {
  _WriteFails(super.db);

  @override
  Future<int> insert(WaterEntry entry) =>
      Future.error(StateError('fallo de escritura simulado'));
}

Widget _wrap(HydrationProvider water, ProfileProvider profile, Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: water),
      ChangeNotifierProvider.value(value: profile),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    await initializeDateFormatting('es');
  });

  late AppDatabase db;
  late ProfileProvider profile;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting();
    profile = ProfileProvider(const ProfileRepository());
  });

  Future<void> openSheet(WidgetTester tester, HydrationProvider water) async {
    await tester.runAsync(() => db.database);
    addTearDown(db.close);
    await tester.pumpWidget(
      _wrap(
        water,
        profile,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => WaterFormSheet.show(context),
              child: const Text('Abrir formulario'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir formulario'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('amountField')), '250');
    await tester.pump();
  }

  /// Pulsa Guardar dos veces seguidas y espera a que el provider termine.
  Future<void> doubleTapSave(
    WidgetTester tester,
    HydrationProvider water,
  ) async {
    final onSave = tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, 'Guardar'))
        .onPressed!;
    await tester.runAsync(() async {
      final finished = Completer<void>();
      void onChanged() {
        if (!finished.isCompleted) finished.complete();
      }

      water.addListener(onChanged);
      try {
        onSave();
        onSave();
        await finished.future.timeout(const Duration(seconds: 10));
        // Deja terminar la continuación del formulario (cerrar o rehabilitar).
        await Future<void>.delayed(const Duration(milliseconds: 50));
      } finally {
        water.removeListener(onChanged);
      }
    });
  }

  testWidgets(
    'guardó pero falló la recarga: el formulario se cierra y no duplica',
    (tester) async {
      final water = HydrationProvider(_ReadFailsAfterInsert(db));
      await openSheet(tester, water);

      await doubleTapSave(tester, water);
      await tester.pumpAndSettle();

      expect(water.error, contains('se guardó'));
      final rows = await tester.runAsync(WaterRepository(db).getAll);
      expect(rows, hasLength(1), reason: 'una sola escritura');
      expect(
        find.byKey(const Key('amountField')),
        findsNothing,
        reason: 'el formulario se cerró: no se puede reenviar',
      );
    },
  );

  testWidgets(
    'si la escritura falla, el formulario sigue abierto, sin filas y editable',
    (tester) async {
      final water = HydrationProvider(_WriteFails(db));
      await openSheet(tester, water);

      await doubleTapSave(tester, water);
      await tester.pump();

      expect(water.error, contains('No se hizo ningún cambio'));
      final rows = await tester.runAsync(WaterRepository(db).getAll);
      expect(rows, isEmpty);
      expect(find.byKey(const Key('amountField')), findsOneWidget);
      final save = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Guardar'),
      );
      expect(save.onPressed, isNotNull, reason: 'se puede reintentar');
    },
  );
}
