import 'dart:async';

import 'package:fitlife/data/database/app_database.dart';
import 'package:fitlife/data/repositories/step_repository.dart';
import 'package:fitlife/providers/step_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

typedef _Sample = ({double x, double y, double z});

/// Repositorio con fallos y esperas controladas para reproducir D-11.
class _ControlledRepository extends StepRepository {
  _ControlledRepository(super.db);

  /// Con `true`, `addSteps` lanza antes de escribir.
  bool failWrites = false;

  /// Si no es null, `addSteps` espera a que se complete antes de escribir.
  Completer<void>? gate;

  /// Cuántas veces se llamó a `addSteps`.
  int writeCalls = 0;

  @override
  Future<void> addSteps(String dayKey, int delta) async {
    writeCalls++;
    final g = gate;
    if (g != null) await g.future;
    if (failWrites) throw StateError('fallo inyectado');
    await super.addSteps(dayKey, delta);
  }
}

void main() {
  late AppDatabase db;
  late _ControlledRepository repo;
  late StreamController<_Sample> ctrl;
  late DateTime now;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = AppDatabase.forTesting();
    await db.database;
    repo = _ControlledRepository(db);
    ctrl = StreamController<_Sample>();
    now = DateTime(2026, 5, 4, 10);
  });

  tearDown(() async {
    // Sin await: en un stream de una sola suscripción que nunca se escuchó,
    // el Future de close() no se completa.
    unawaited(ctrl.close());
    await db.close();
  });

  StepProvider build() => StepProvider(
    repo,
    accelerometer: () => ctrl.stream,
    clock: () => now,
    sensorTimeout: const Duration(seconds: 5),
  );

  /// Emite [n] pasos, avanzando el reloj 400 ms entre uno y otro.
  Future<void> walk(int n) async {
    for (var i = 0; i < n; i++) {
      ctrl.add((x: 0, y: 0, z: 9.8)); // rearma
      await Future<void>.delayed(Duration.zero);
      now = now.add(const Duration(milliseconds: 400));
      ctrl.add((x: 0, y: 0, z: 13)); // pico
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<int> saved(String day) async =>
      (await repo.getForDay(day))?.steps ?? 0;

  test(
    'un paso a las 23:59:59 es de ese día aunque se guarde después',
    () async {
      now = DateTime(2026, 5, 4, 23, 59, 59);
      final p = build();
      await p.load();
      await p.start();
      ctrl.add((x: 0, y: 0, z: 9.8));
      await Future<void>.delayed(Duration.zero);
      ctrl.add((x: 0, y: 0, z: 13));
      await Future<void>.delayed(Duration.zero);

      // Medianoche: el reloj cambia de día antes de guardar.
      now = DateTime(2026, 5, 5, 0, 0, 2);
      await p.stop();

      expect(await saved('2026-05-04'), 1);
      expect(await saved('2026-05-05'), 0);
      expect(p.todaySteps, 0);
      p.dispose();
    },
  );

  test('pasos antes y después de medianoche van cada uno a su día', () async {
    now = DateTime(2026, 5, 4, 23, 59, 50);
    final p = build();
    await p.load();
    await p.start();
    await walk(3); // 23:59:51 – 23:59:52
    now = DateTime(2026, 5, 5, 0, 0, 5);
    await walk(2);
    await p.stop();

    expect(await saved('2026-05-04'), 3);
    expect(await saved('2026-05-05'), 2);
    expect(p.todaySteps, 2);
    expect(p.stepsInRange(DateTime(2026, 5, 4), DateTime(2026, 5, 6)), 5);
    // El rango es [from, to): el día 5 queda fuera de [4, 5).
    expect(p.stepsInRange(DateTime(2026, 5, 4), DateTime(2026, 5, 5)), 3);
    p.dispose();
  });

  test('un guardado lento no hace que un paso cambie de día', () async {
    final p = build();
    await p.load();
    await p.start();
    repo.gate = Completer<void>();
    now = DateTime(2026, 5, 4, 23, 59, 58);
    await walk(1);
    unawaited(p.flush()); // empieza a guardar y queda esperando la compuerta
    await Future<void>.delayed(Duration.zero);

    now = DateTime(2026, 5, 5, 0, 0, 3);
    await walk(1); // paso de otro día mientras el primero aún se guarda
    repo.gate!.complete();
    repo.gate = null;
    await p.stop();

    expect(await saved('2026-05-04'), 1);
    expect(await saved('2026-05-05'), 1);
    p.dispose();
  });

  test('stop() guarda todos los pasos aunque no se llegó a 20', () async {
    final p = build();
    await p.load();
    await p.start();
    await walk(7);
    expect(p.todaySteps, 7);
    expect(await saved('2026-05-04'), 0); // aún solo en memoria
    await p.stop();
    expect(await saved('2026-05-04'), 7);
    expect(p.todaySteps, 7);
    expect(p.error, isNull);
    p.dispose();
  });

  test('no se cuentan muestras que llegan tras detener', () async {
    final p = build();
    await p.load();
    await p.start();
    await walk(3);
    await p.stop();
    await walk(5); // el sensor ya no escucha
    expect(p.todaySteps, 3);
    expect(await saved('2026-05-04'), 3);
    p.dispose();
  });

  test('recargar durante el conteo no descarta pasos sin guardar', () async {
    final p = build();
    await p.load();
    await p.start();
    await walk(5);
    await p.load(); // p. ej. actualizar la pantalla mientras camina
    expect(p.todaySteps, 5);
    await walk(2);
    await p.stop();
    expect(await saved('2026-05-04'), 7);
    p.dispose();
  });

  test('cada 20 pasos se guarda sin esperar a detener', () async {
    final p = build();
    await p.load();
    await p.start();
    await walk(20);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(await saved('2026-05-04'), 20);
    await p.stop();
    expect(await saved('2026-05-04'), 20); // no se duplicó al detener
    p.dispose();
  });

  test('guarda también por tiempo (flushInterval) con pocos pasos', () async {
    final p = StepProvider(
      repo,
      accelerometer: () => ctrl.stream,
      clock: () => now,
      sensorTimeout: const Duration(seconds: 5),
      flushInterval: const Duration(seconds: 10),
    );
    await p.load();
    await p.start();
    await walk(2);
    now = now.add(const Duration(seconds: 20));
    await walk(1); // el paso llega tras superar el intervalo
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(await saved('2026-05-04'), 3);
    await p.stop();
    expect(await saved('2026-05-04'), 3);
    p.dispose();
  });

  test(
    'un guardado fallido conserva los pasos y se reintenta sin duplicar',
    () async {
      final p = build();
      await p.load();
      await p.start();
      repo.failWrites = true;
      await walk(20); // dispara el guardado automático, que falla
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(p.todaySteps, 20); // siguen contados en memoria
      expect(await saved('2026-05-04'), 0);
      expect(p.error, isNotNull);

      repo.failWrites = false;
      await walk(3);
      await p.stop();
      expect(await saved('2026-05-04'), 23); // 20 + 3, cada paso una sola vez
      expect(p.todaySteps, 23);
      expect(p.error, isNull);
      p.dispose();
    },
  );

  group('pasos manuales', () {
    test('suma una vez y persiste', () async {
      final p = build();
      await p.load();
      expect(await p.addManualSteps(120), isTrue);
      expect(p.todaySteps, 120);
      expect(await saved('2026-05-04'), 120);
      expect(p.history.first.steps, 120);
      p.dispose();
    });

    test('funciona sin sensor (dispositivo no compatible)', () async {
      final p = StepProvider(
        repo,
        accelerometer: () => Stream<_Sample>.error(StateError('sin sensor')),
        clock: () => now,
      );
      await p.load();
      await p.start();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(p.isSupported, isFalse);
      expect(p.isTracking, isFalse);
      expect(await p.addManualSteps(500), isTrue);
      expect(p.todaySteps, 500);
      expect(await saved('2026-05-04'), 500);
      p.dispose();
    });

    test(
      'si falla guardar no se aplica nada y reintentar no duplica',
      () async {
        final p = build();
        await p.load();
        await p.addManualSteps(100);
        repo.failWrites = true;
        expect(await p.addManualSteps(50), isFalse);
        expect(p.todaySteps, 100);
        expect(await saved('2026-05-04'), 100);
        expect(p.error, isNotNull);

        repo.failWrites = false;
        expect(await p.addManualSteps(50), isTrue);
        expect(p.todaySteps, 150);
        expect(await saved('2026-05-04'), 150);
        expect(p.error, isNull);
        p.dispose();
      },
    );

    test('rechaza cantidades fuera de 1 a 50.000 sin escribir', () async {
      final p = build();
      await p.load();
      expect(await p.addManualSteps(0), isFalse);
      expect(await p.addManualSteps(-5), isFalse);
      expect(await p.addManualSteps(StepProvider.maxManualSteps + 1), isFalse);
      expect(repo.writeCalls, 0);
      expect(p.todaySteps, 0);
      p.dispose();
    });

    test(
      'dos registros manuales simultáneos se suman sin perder ninguno',
      () async {
        final p = build();
        await p.load();
        final results = await Future.wait([
          p.addManualSteps(5),
          p.addManualSteps(7),
        ]);
        expect(results, [true, true]);
        expect(p.todaySteps, 12);
        expect(await saved('2026-05-04'), 12);
        p.dispose();
      },
    );

    test('manual y sensor a la vez: el total es la suma exacta', () async {
      final p = build();
      await p.load();
      await p.start();
      await walk(4);
      final manual = p.addManualSteps(30);
      await walk(3);
      await manual;
      await p.stop();
      expect(p.todaySteps, 37);
      expect(await saved('2026-05-04'), 37);
      p.dispose();
    });
  });

  test('stepsInRange incluye guardados y pendientes', () async {
    final p = build();
    await p.load();
    await p.addManualSteps(100);
    await p.start();
    await walk(5); // pendientes de guardar
    expect(p.stepsInRange(DateTime(2026, 5, 4), DateTime(2026, 5, 5)), 105);
    expect(p.stepsInRange(DateTime(2026, 5, 3), DateTime(2026, 5, 4)), 0);
    await p.stop();
    p.dispose();
  });

  test('sobrevive a un reinicio: lo guardado se recupera y se suma', () async {
    final first = build();
    await first.load();
    await first.start();
    await walk(6);
    await first.stop();
    first.dispose();

    final second = build();
    await second.load();
    expect(second.todaySteps, 6);
    await second.addManualSteps(4);
    expect(second.todaySteps, 10);
    expect(await saved('2026-05-04'), 10);
    second.dispose();
  });

  test('start() sin load() no pisa los pasos ya guardados del día', () async {
    await repo.addSteps('2026-05-04', 200);
    final p = build(); // sin load()
    await p.start();
    await walk(3);
    await p.stop();
    expect(await saved('2026-05-04'), 203);
    p.dispose();
  });

  test('dispose con guardados en cola no lanza errores', () async {
    final p = build();
    await p.load();
    await p.start();
    repo.gate = Completer<void>();
    await walk(20); // guardado automático en espera
    p.dispose();
    repo.gate!.complete();
    repo.gate = null;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    // Si algún notifyListeners tras dispose lanzara, la prueba fallaría.
    expect(await saved('2026-05-04'), 20);
  });

  test(
    'dispose durante un registro manual no lo reporta como fallido',
    () async {
      final p = build();
      await p.load();
      repo.gate = Completer<void>();
      final pending = p.addManualSteps(5);
      await Future<void>.delayed(Duration.zero);
      p.dispose();
      repo.gate!.complete();
      repo.gate = null;
      expect(await pending, isTrue);
      expect(await saved('2026-05-04'), 5);
    },
  );

  test(
    'StepRepository.addSteps acumula y rechaza incrementos no positivos',
    () async {
      final r = StepRepository(db);
      await r.addSteps('2026-05-04', 10);
      expect((await r.getForDay('2026-05-04'))?.steps, 10);
      await r.addSteps('2026-05-04', 5);
      expect((await r.getForDay('2026-05-04'))?.steps, 15);
      await r.addSteps('2026-05-05', 1);
      expect((await r.getAll()).map((e) => '${e.day}:${e.steps}'), [
        '2026-05-05:1',
        '2026-05-04:15',
      ]);
      await expectLater(() => r.addSteps('2026-05-04', 0), throwsArgumentError);
      await expectLater(
        () => r.addSteps('2026-05-04', -1),
        throwsArgumentError,
      );
      expect((await r.getForDay('2026-05-04'))?.steps, 15);
    },
  );
}
