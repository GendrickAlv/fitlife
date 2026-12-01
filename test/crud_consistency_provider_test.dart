import 'package:fitlife/core/constants.dart';
import 'package:fitlife/data/database/app_database.dart';
import 'package:fitlife/data/models/activity.dart';
import 'package:fitlife/data/models/challenge.dart';
import 'package:fitlife/data/models/routine.dart';
import 'package:fitlife/data/models/user_profile.dart';
import 'package:fitlife/data/models/water_entry.dart';
import 'package:fitlife/data/models/weight_entry.dart';
import 'package:fitlife/data/repositories/activity_repository.dart';
import 'package:fitlife/data/repositories/challenge_repository.dart';
import 'package:fitlife/data/repositories/profile_repository.dart';
import 'package:fitlife/data/repositories/routine_repository.dart';
import 'package:fitlife/data/repositories/water_repository.dart';
import 'package:fitlife/data/repositories/weight_repository.dart';
import 'package:fitlife/providers/activity_provider.dart';
import 'package:fitlife/providers/challenge_provider.dart';
import 'package:fitlife/providers/hydration_provider.dart';
import 'package:fitlife/providers/mutation_result.dart';
import 'package:fitlife/providers/profile_provider.dart';
import 'package:fitlife/providers/routine_provider.dart';
import 'package:fitlife/providers/weight_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Interruptores para simular los dos fallos que D-10 debe distinguir.
class Faults {
  /// La escritura lanza sin tocar la base de datos.
  bool failWrite = false;

  /// La escritura se confirma, pero la siguiente lectura falla (una sola vez).
  bool failReadAfterWrite = false;

  bool _pendingReadFailure = false;

  /// Envuelve una escritura del repositorio real.
  Future<T> write<T>(Future<T> Function() op) async {
    if (failWrite) throw StateError('fallo de escritura simulado');
    final result = await op();
    _pendingReadFailure = failReadAfterWrite;
    return result;
  }

  /// Envuelve una lectura del repositorio real.
  Future<T> read<T>(Future<T> Function() op) {
    if (_pendingReadFailure) {
      _pendingReadFailure = false;
      return Future.error(StateError('fallo de lectura simulado'));
    }
    return op();
  }
}

class _Water extends WaterRepository {
  _Water(super.db, this.faults);
  final Faults faults;

  @override
  Future<int> insert(WaterEntry e) => faults.write(() => super.insert(e));
  @override
  Future<void> update(WaterEntry e) => faults.write(() => super.update(e));
  @override
  Future<void> delete(int id) => faults.write(() => super.delete(id));
  @override
  Future<List<WaterEntry>> getAll() => faults.read(() => super.getAll());
}

class _Weight extends WeightRepository {
  _Weight(super.db, this.faults);
  final Faults faults;

  @override
  Future<int> insert(WeightEntry e) => faults.write(() => super.insert(e));
  @override
  Future<void> update(WeightEntry e) => faults.write(() => super.update(e));
  @override
  Future<void> delete(int id) => faults.write(() => super.delete(id));
  @override
  Future<List<WeightEntry>> getAll() => faults.read(() => super.getAll());
}

class _Activity extends ActivityRepository {
  _Activity(super.db, this.faults);
  final Faults faults;

  @override
  Future<int> insert(Activity a) => faults.write(() => super.insert(a));
  @override
  Future<void> update(Activity a) => faults.write(() => super.update(a));
  @override
  Future<void> delete(int id) => faults.write(() => super.delete(id));
  @override
  Future<List<Activity>> getAll() => faults.read(() => super.getAll());
}

class _Routine extends RoutineRepository {
  _Routine(super.db, this.faults);
  final Faults faults;

  @override
  Future<int> insert(Routine r) => faults.write(() => super.insert(r));
  @override
  Future<void> update(Routine r) => faults.write(() => super.update(r));
  @override
  Future<void> delete(int id) => faults.write(() => super.delete(id));
  @override
  Future<void> toggleFavorite(int id) =>
      faults.write(() => super.toggleFavorite(id));
  @override
  Future<List<Routine>> getAll() => faults.read(() => super.getAll());
}

class _Challenge extends ChallengeRepository {
  _Challenge(super.db, this.faults);
  final Faults faults;

  @override
  Future<int> insert(Challenge c) => faults.write(() => super.insert(c));
  @override
  Future<void> update(Challenge c) => faults.write(() => super.update(c));
  @override
  Future<void> delete(int id) => faults.write(() => super.delete(id));
  @override
  Future<List<Challenge>> getAll() => faults.read(() => super.getAll());
}

class _FailingProfileRepository extends ProfileRepository {
  const _FailingProfileRepository();

  @override
  Future<void> save(UserProfile profile) =>
      Future.error(StateError('fallo de guardado simulado'));
}

void main() {
  late AppDatabase db;
  late Faults faults;

  setUpAll(sqfliteFfiInit);
  setUp(() async {
    db = AppDatabase.forTesting();
    await db.database;
    faults = Faults();
  });
  tearDown(() => db.close());

  group('runMutation', () {
    test('escritura fallida: no se recarga y el resultado es failed', () async {
      var reloaded = false;
      final outcome = await runMutation<int>(
        write: () async => throw StateError('x'),
        reload: () async {
          reloaded = true;
          return 1;
        },
      );
      expect(outcome.result, MutationResult.failed);
      expect(outcome.result.wasSaved, isFalse);
      expect(reloaded, isFalse);
      expect(outcome.data, isNull);
      expect(outcome.error, contains('No se hizo ningún cambio'));
    });

    test('escritura buena y recarga fallida es savedButStale', () async {
      final outcome = await runMutation<int>(
        write: () async {},
        reload: () async => throw StateError('x'),
      );
      expect(outcome.result, MutationResult.savedButStale);
      expect(outcome.result.wasSaved, isTrue);
      expect(outcome.data, isNull);
      expect(outcome.error, contains('se guardó'));
    });

    test('escritura y recarga buenas es saved con datos y sin error', () async {
      final outcome = await runMutation<int>(
        write: () async {},
        reload: () async => 7,
      );
      expect(outcome.result, MutationResult.saved);
      expect(outcome.data, 7);
      expect(outcome.error, isNull);
    });
  });

  group('HydrationProvider (D-10)', () {
    late HydrationProvider p;
    late WaterRepository truth;
    final now = DateTime(2026, 11, 29, 10);

    setUp(() async {
      p = HydrationProvider(_Water(db, faults));
      truth = WaterRepository(db); // lectura real, sin fallos
      await p.load();
    });

    test('camino feliz: saved, sin error y una sola fila', () async {
      final r = await p.add(WaterEntry(amountMl: 250, date: now));
      expect(r, MutationResult.saved);
      expect(p.error, isNull);
      expect(p.entries, hasLength(1));
      expect(await truth.getAll(), hasLength(1));
    });

    test('add: si la escritura falla no queda ninguna fila', () async {
      faults.failWrite = true;
      final r = await p.add(WaterEntry(amountMl: 250, date: now));
      expect(r, MutationResult.failed);
      expect(p.error, isNotNull);
      expect(p.entries, isEmpty);
      expect(await truth.getAll(), isEmpty);
    });

    test('add: guardó pero falló la recarga; recargar no duplica', () async {
      faults.failReadAfterWrite = true;
      final r = await p.add(WaterEntry(amountMl: 250, date: now));
      faults.failReadAfterWrite = false;

      expect(r, MutationResult.savedButStale);
      expect(p.error, contains('se guardó'));
      expect(p.entries, isEmpty, reason: 'lista en memoria desactualizada');
      expect(await truth.getAll(), hasLength(1), reason: 'pero sí se guardó');

      await p.load(); // recuperar sin repetir la escritura
      expect(p.error, isNull);
      expect(p.entries, hasLength(1));
      expect(await truth.getAll(), hasLength(1));
    });

    test('update: escritura fallida deja el dato anterior intacto', () async {
      await p.add(WaterEntry(amountMl: 250, date: now));
      final original = p.entries.single;
      faults.failWrite = true;
      final r = await p.update(original.copyWith(amountMl: 500));
      expect(r, MutationResult.failed);
      expect((await truth.getAll()).single.amountMl, 250);
      expect(p.entries.single.amountMl, 250);
    });

    test('update: guardó pero falló la recarga', () async {
      await p.add(WaterEntry(amountMl: 250, date: now));
      final original = p.entries.single;
      faults.failReadAfterWrite = true;
      final r = await p.update(original.copyWith(amountMl: 500));
      faults.failReadAfterWrite = false;

      expect(r, MutationResult.savedButStale);
      expect((await truth.getAll()).single.amountMl, 500);
      expect(p.entries.single.amountMl, 250, reason: 'vista desactualizada');
      await p.load();
      expect(p.entries.single.amountMl, 500);
    });

    test('delete: guardó pero falló la recarga', () async {
      await p.add(WaterEntry(amountMl: 250, date: now));
      final id = p.entries.single.id!;
      faults.failReadAfterWrite = true;
      final r = await p.delete(id);
      faults.failReadAfterWrite = false;

      expect(r, MutationResult.savedButStale);
      expect(await truth.getAll(), isEmpty);
      expect(p.entries, hasLength(1), reason: 'vista desactualizada');
      await p.load();
      expect(p.entries, isEmpty);
    });

    test('delete: la escritura fallida conserva la fila', () async {
      await p.add(WaterEntry(amountMl: 250, date: now));
      faults.failWrite = true;
      final r = await p.delete(p.entries.single.id!);
      expect(r, MutationResult.failed);
      expect(await truth.getAll(), hasLength(1));
    });
  });

  group('WeightProvider (D-10)', () {
    late WeightProvider p;
    late WeightRepository truth;
    final day = DateTime(2026, 11, 28);

    setUp(() async {
      p = WeightProvider(_Weight(db, faults));
      truth = WeightRepository(db);
      await p.load();
    });

    test('add fallido no crea fila y add stale no duplica', () async {
      faults.failWrite = true;
      expect(
        await p.add(WeightEntry(weightKg: 72.5, date: day)),
        MutationResult.failed,
      );
      expect(await truth.getAll(), isEmpty);

      faults.failWrite = false;
      faults.failReadAfterWrite = true;
      expect(
        await p.add(WeightEntry(weightKg: 72.5, date: day)),
        MutationResult.savedButStale,
      );
      faults.failReadAfterWrite = false;
      expect(await truth.getAll(), hasLength(1));
      await p.load();
      expect(p.entries, hasLength(1));
      expect(p.latest?.weightKg, 72.5);
    });

    test('delete stale: la fila ya no está en la base de datos', () async {
      await p.add(WeightEntry(weightKg: 72.5, date: day));
      faults.failReadAfterWrite = true;
      final r = await p.delete(p.entries.single.id!);
      faults.failReadAfterWrite = false;
      expect(r, MutationResult.savedButStale);
      expect(await truth.getAll(), isEmpty);
      await p.load();
      expect(p.entries, isEmpty);
    });
  });

  group('ActivityProvider (D-10)', () {
    late ActivityProvider p;
    late ActivityRepository truth;
    Activity sample() => Activity(
      title: 'Caminata ficticia',
      category: 'Cardio',
      durationMinutes: 30,
      calories: 120,
      date: DateTime(2026, 11, 28, 8),
    );

    setUp(() async {
      p = ActivityProvider(_Activity(db, faults));
      truth = ActivityRepository(db);
      await p.load();
    });

    test('add fallido no crea fila y add stale no duplica', () async {
      faults.failWrite = true;
      expect(await p.add(sample()), MutationResult.failed);
      expect(await truth.getAll(), isEmpty);

      faults.failWrite = false;
      faults.failReadAfterWrite = true;
      expect(await p.add(sample()), MutationResult.savedButStale);
      faults.failReadAfterWrite = false;
      expect(await truth.getAll(), hasLength(1));
      await p.load();
      expect(p.activities, hasLength(1));
    });

    test('update stale conserva la identidad del registro', () async {
      await p.add(sample());
      final saved = p.activities.single;
      faults.failReadAfterWrite = true;
      final r = await p.update(
        Activity(
          id: saved.id,
          title: 'Caminata editada',
          category: saved.category,
          durationMinutes: saved.durationMinutes,
          calories: saved.calories,
          date: saved.date,
        ),
      );
      faults.failReadAfterWrite = false;
      expect(r, MutationResult.savedButStale);
      final rows = await truth.getAll();
      expect(rows, hasLength(1));
      expect(rows.single.id, saved.id);
      expect(rows.single.title, 'Caminata editada');
    });
  });

  group('RoutineProvider (D-10)', () {
    late RoutineProvider p;
    late RoutineRepository truth;
    Routine sample() => Routine(
      name: 'Rutina ficticia',
      category: 'Fuerza',
      difficulty: 'Principiante',
      durationMinutes: 30,
      estimatedCalories: 150,
      exercises: const [Exercise(name: 'Sentadilla', sets: 3, reps: 10)],
      createdAt: DateTime(2026, 11, 20),
    );

    setUp(() async {
      p = RoutineProvider(_Routine(db, faults));
      truth = RoutineRepository(db);
      await p.load();
    });

    test('add fallido no crea fila y add stale no duplica', () async {
      faults.failWrite = true;
      expect(await p.add(sample()), MutationResult.failed);
      expect(await truth.getAll(), isEmpty);

      faults.failWrite = false;
      faults.failReadAfterWrite = true;
      expect(await p.add(sample()), MutationResult.savedButStale);
      faults.failReadAfterWrite = false;
      expect(await truth.getAll(), hasLength(1));
      await p.load();
      expect(p.routines, hasLength(1));
    });

    test('toggleFavorite stale: el cambio sí quedó guardado', () async {
      await p.add(sample());
      final id = p.routines.single.id!;
      faults.failReadAfterWrite = true;
      final r = await p.toggleFavorite(id);
      faults.failReadAfterWrite = false;
      expect(r, MutationResult.savedButStale);
      expect((await truth.getAll()).single.isFavorite, isTrue);
      expect(p.routines.single.isFavorite, isFalse, reason: 'vista antigua');
      await p.load();
      expect(p.routines.single.isFavorite, isTrue);
    });

    test('delete fallido conserva la rutina', () async {
      await p.add(sample());
      faults.failWrite = true;
      expect(await p.delete(p.routines.single.id!), MutationResult.failed);
      expect(await truth.getAll(), hasLength(1));
    });
  });

  group('ChallengeProvider (D-10)', () {
    late ChallengeProvider p;
    late ChallengeRepository truth;
    Challenge sample() => Challenge(
      title: 'Reto ficticio',
      type: ChallengeType.workouts,
      target: 3,
      weekStart: DateTime(2026, 11, 23),
      createdAt: DateTime(2026, 11, 23, 9),
    );

    setUp(() async {
      p = ChallengeProvider(_Challenge(db, faults));
      truth = ChallengeRepository(db);
      await p.load();
    });

    test('add fallido no crea fila y add stale no duplica', () async {
      faults.failWrite = true;
      expect(await p.add(sample()), MutationResult.failed);
      expect(await truth.getAll(), isEmpty);

      faults.failWrite = false;
      faults.failReadAfterWrite = true;
      expect(await p.add(sample()), MutationResult.savedButStale);
      faults.failReadAfterWrite = false;
      expect(await truth.getAll(), hasLength(1));
      await p.load();
      expect(p.challenges, hasLength(1));
    });

    test('delete stale: ya no existe en la base de datos', () async {
      await p.add(sample());
      faults.failReadAfterWrite = true;
      final r = await p.delete(p.challenges.single.id!);
      faults.failReadAfterWrite = false;
      expect(r, MutationResult.savedButStale);
      expect(await truth.getAll(), isEmpty);
    });
  });

  group('ProfileProvider', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('guardar con éxito devuelve saved y conserva el cambio', () async {
      final p = ProfileProvider(const ProfileRepository());
      await p.load();
      final r = await p.update(p.profile.copyWith(name: 'Persona Ficticia'));
      expect(r, MutationResult.saved);
      expect(p.error, isNull);
      expect(p.profile.name, 'Persona Ficticia');
    });

    test('si guardar falla se vuelve al perfil anterior', () async {
      final p = ProfileProvider(const _FailingProfileRepository());
      final before = p.profile;
      final r = await p.update(
        before.copyWith(name: 'No guardado', themeMode: ThemeMode.dark),
      );
      expect(r, MutationResult.failed);
      expect(p.error, isNotNull);
      expect(p.profile.name, before.name);
      expect(p.themeMode, before.themeMode);
    });
  });
}
