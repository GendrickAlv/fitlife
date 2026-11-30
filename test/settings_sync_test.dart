import 'package:fitlife/core/theme/app_theme.dart';
import 'package:fitlife/data/repositories/profile_repository.dart';
import 'package:fitlife/providers/profile_provider.dart';
import 'package:fitlife/screens/settings/settings_screen.dart';
import 'package:fitlife/services/onboarding_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
  });

  Future<(ProfileProvider, OnboardingService)> pumpSettings(
    WidgetTester tester, {
    Map<String, Object> initialPrefs = const {},
  }) async {
    SharedPreferences.setMockInitialValues({
      'profile_name': 'Ana',
      'profile_height_cm': 165.0,
      'profile_weekly_workouts': 3,
      'e03_onboarding_version': 1,
      'e03_onboarding_status': 'completed',
      ...initialPrefs,
    });
    final profile = ProfileProvider(const ProfileRepository());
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
}
