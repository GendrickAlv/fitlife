import 'dart:async';

import 'package:fitlife/core/theme/app_theme.dart';
import 'package:fitlife/data/models/user_profile.dart';
import 'package:fitlife/data/repositories/profile_repository.dart';
import 'package:fitlife/providers/profile_provider.dart';
import 'package:fitlife/screens/settings/settings_screen.dart';
import 'package:fitlife/services/onboarding_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/failing_preferences.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
  });

  Future<(ProfileProvider, OnboardingService)> pumpSettings(
    WidgetTester tester, {
    Map<String, Object> initialPrefs = const {},
    Set<String> rejectedKeys = const {},
    ProfileRepository repository = const ProfileRepository(),
  }) async {
    final store = FailingPreferences.install({
      'profile_name': 'Ana',
      'profile_height_cm': 165.0,
      'profile_weekly_workouts': 3,
      'e03_onboarding_version': 1,
      'e03_onboarding_status': 'completed',
      ...initialPrefs,
    });
    store.rejectedKeys.addAll(rejectedKeys);
    addTearDown(store.restore);
    final profile = ProfileProvider(repository);
    final onboarding = OnboardingService();
    await profile.load();
    await onboarding.load();

    await tester.binding.setSurfaceSize(const Size(360, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: profile),
          ChangeNotifierProvider.value(value: onboarding),
        ],
        child: Consumer<ProfileProvider>(
          builder: (context, p, _) => MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: p.themeMode,
            locale: const Locale('es'),
            supportedLocales: const [Locale('es')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const SettingsScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    return (profile, onboarding);
  }

  Future<void> openLastStep(WidgetTester tester, String name) async {
    await tester.tap(find.text('Completar perfil y bienvenida'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('onboarding-name')), name);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
    }
  }

  Future<UserProfile> readStoredProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return const ProfileRepository().load();
  }

  testWidgets(
    'editar en onboarding desde Ajustes sincroniza controladores al volver',
    (tester) async {
      final (profile, _) = await pumpSettings(tester);
      await tester.tap(find.text('Completar perfil y bienvenida'));
      await tester.pumpAndSettle();

      expect(find.text('1 de 3'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('onboarding-name')),
        'Sofía',
      );
      await tester.enterText(
        find.byKey(const ValueKey('onboarding-height')),
        '172',
      );
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('5'));
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Guardar preferencias'));
      await tester.pumpAndSettle();

      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(profile.profile.name, 'Sofía');
      expect(profile.profile.heightCm, 172);
      expect(profile.profile.weeklyWorkoutGoal, 5);
      expect((await readStoredProfile()).name, 'Sofía');

      // Guardar de nuevo en Ajustes no debe revertir los valores recién guardados.
      await tester.tap(find.text('Guardar'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(profile.profile.name, 'Sofía');
      expect(profile.profile.heightCm, 172);
      expect(profile.profile.weeklyWorkoutGoal, 5);
    },
  );

  testWidgets(
    'cambios pendientes en Ajustes piden confirmación y cancelar onboarding no altera perfil',
    (tester) async {
      final (profile, _) = await pumpSettings(tester);

      await tester.enterText(
        find.byKey(const ValueKey('name_field')),
        'Borrador',
      );
      await tester.pump();

      await tester.tap(find.text('Completar perfil y bienvenida'));
      await tester.pumpAndSettle();

      expect(find.text('Tienes cambios sin guardar'), findsOneWidget);
      await tester.tap(find.text('Seguir editando'));
      await tester.pumpAndSettle();

      expect(find.text('Borrador'), findsOneWidget);
      expect(profile.profile.name, 'Ana');

      await tester.tap(find.text('Completar perfil y bienvenida'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Descartar y abrir'));
      await tester.pumpAndSettle();

      expect(find.text('1 de 3'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('onboarding-name')),
        'Temporal',
      );
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();

      // Cambio de tema en vivo se aplica inmediatamente aunque luego se cancele.
      await tester.tap(find.text('Oscuro'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(profile.themeMode, ThemeMode.dark);

      // Cancelar regresando con Atrás no guarda el nombre temporal.
      await tester.tap(find.byTooltip('Atrás'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Atrás'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Atrás'));
      await tester.pumpAndSettle();

      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(profile.profile.name, 'Ana');
      expect(find.text('Ana'), findsOneWidget);
      expect(profile.themeMode, ThemeMode.dark);
    },
  );

  testWidgets('Ajustes conserva el perfil tras un guardado parcial y Atrás', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      rejectedKeys: {'flutter.e04_onboarding_snapshot'},
    );
    await openLastStep(tester, 'Perfil nuevo');
    await tester.tap(find.text('Guardar preferencias'));
    await tester.pumpAndSettle();
    expect(
      find.text('No se pudo guardar la configuración. Inténtalo de nuevo.'),
      findsOneWidget,
    );
    expect((await readStoredProfile()).name, 'Perfil nuevo');

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip('Atrás'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Perfil nuevo'), findsOneWidget);
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Perfil guardado'), findsOneWidget);
    expect((await readStoredProfile()).name, 'Perfil nuevo');
  });

  testWidgets(
    'un perfil rechazado por la plataforma impide confirmar el flujo',
    (tester) async {
      final (profile, onboarding) = await pumpSettings(
        tester,
        initialPrefs: {'e03_onboarding_status': 'skipped'},
        rejectedKeys: {'flutter.profile_name'},
      );
      await openLastStep(tester, 'Perfil rechazado');
      await tester.tap(find.text('Guardar preferencias'));
      await tester.pumpAndSettle();
      expect(profile.error, isNull);
      expect((await readStoredProfile()).name, 'Ana');
      expect(
        find.text(
          'No se pudo confirmar el guardado del perfil. Inténtalo de nuevo.',
        ),
        findsOneWidget,
      );
      final reopened = OnboardingService();
      await reopened.load();
      expect(reopened.status, OnboardingStatus.skipped);
      expect(onboarding.status, OnboardingStatus.skipped);
    },
  );

  testWidgets('tema y cierre se excluyen y cada guardado conserva su error', (
    tester,
  ) async {
    final repository = _DelayedProfileRepository();
    await pumpSettings(tester, repository: repository);
    await openLastStep(tester, 'Perfil nuevo');
    final finish = find.widgetWithText(FilledButton, 'Guardar preferencias');
    final dark = find.widgetWithText(ChoiceChip, 'Oscuro');
    final light = find.widgetWithText(ChoiceChip, 'Claro');
    final error = find.text(
      'No se pudo confirmar el guardado del perfil. Inténtalo de nuevo.',
    );

    final themeWrite = Completer<void>();
    repository.delay = themeWrite.future;
    await tester.tap(dark);
    await tester.pumpAndSettle();
    expect(repository.writes, 1);
    expect(tester.widget<FilledButton>(finish).onPressed, isNull);
    themeWrite.completeError(StateError('fallo de tema simulado'));
    await tester.pumpAndSettle();
    expect(error, findsOneWidget);
    expect(tester.widget<FilledButton>(finish).onPressed, isNull);

    repository.delay = null;
    await tester.tap(find.text('Recargar'));
    await tester.pumpAndSettle();
    expect(error, findsNothing);
    expect((await readStoredProfile()).themeMode, ThemeMode.dark);
    expect(repository.writes, 2);

    final profileWrite = Completer<void>();
    repository.delay = profileWrite.future;
    await tester.tap(finish);
    await tester.pumpAndSettle();
    expect(repository.writes, 3);
    expect(tester.widget<ChoiceChip>(light).onSelected, isNull);
    profileWrite.completeError(StateError('fallo de perfil simulado'));
    await tester.pumpAndSettle();
    expect(error, findsOneWidget);
    expect((await readStoredProfile()).name, 'Ana');

    repository.delay = null;
    await tester.tap(light);
    await tester.pumpAndSettle();
    expect(error, findsOneWidget);
    expect(repository.writes, 4);
    expect((await readStoredProfile()).name, 'Ana');
  });
}

class _DelayedProfileRepository extends ProfileRepository {
  Future<void>? delay;
  int writes = 0;

  @override
  Future<void> save(UserProfile profile) async {
    writes++;
    await delay;
    await super.save(profile);
  }
}
