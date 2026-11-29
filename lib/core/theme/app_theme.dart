import 'package:material_ui/material_ui.dart';

/// Colores para datos y acciones de una métrica.
class MetricColors {
  const MetricColors(this.accent, this.surface);

  final Color accent;
  final Color surface;
}

/// Paleta de métricas de FitLife para el tema activo.
class AppColors {
  const AppColors._({
    required this.water,
    required this.weight,
    required this.steps,
    required this.training,
    required this.figure,
  });

  final MetricColors water;
  final MetricColors weight;
  final MetricColors steps;
  final MetricColors training;
  final Color figure;

  static const brandForest = Color(0xFF205344);

  static const _light = AppColors._(
    water: MetricColors(Color(0xFF246B92), Color(0xFFE0EEF5)),
    weight: MetricColors(Color(0xFF515B65), Color(0xFFE9ECEF)),
    steps: MetricColors(Color(0xFF3B6960), Color(0xFFE3EEEA)),
    training: MetricColors(Color(0xFF8A5132), Color(0xFFF3E7DC)),
    figure: Color(0xFFCFD7D3),
  );

  static const _dark = AppColors._(
    water: MetricColors(Color(0xFF8FC9E7), Color(0xFF233440)),
    weight: MetricColors(Color(0xFFCAD1D8), Color(0xFF303438)),
    steps: MetricColors(Color(0xFF9BCBBF), Color(0xFF263933)),
    training: MetricColors(Color(0xFFE5B58F), Color(0xFF3C3028)),
    figure: Color(0xFF45504A),
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? _dark : _light;
}

/// Lidera espaciado, superficies y estados Material en ambos temas.
class AppTheme {
  const AppTheme._();

  static final ThemeData light = _build(
    const ColorScheme.light(
      primary: AppColors.brandForest,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFE8EFE6),
      onPrimaryContainer: AppColors.brandForest,
      secondary: Color(0xFF626966),
      secondaryContainer: Color(0xFFEFF1EF),
      onSecondaryContainer: Color(0xFF191C1B),
      tertiary: Color(0xFF8A5132),
      tertiaryContainer: Color(0xFFF3E7DC),
      onTertiaryContainer: Color(0xFF572C17),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF191C1B),
      onSurfaceVariant: Color(0xFF626966),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFEFF1EF),
      surfaceContainer: Color(0xFFEFF1EF),
      surfaceContainerHigh: Color(0xFFE4E8E4),
      outline: Color(0xFF737C75),
      outlineVariant: Color(0xFFDCE2DB),
      surfaceTint: Colors.transparent,
      error: Color(0xFF9E2927),
      onError: Colors.white,
      errorContainer: Color(0xFFFCE5E1),
      onErrorContainer: Color(0xFF711E1C),
      inverseSurface: Color(0xFF282C29),
      onInverseSurface: Color(0xFFF2F4F1),
      inversePrimary: Color(0xFF8FBEA2),
    ),
    const Color(0xFFF6F8F4),
  );

  static final ThemeData dark = _build(
    const ColorScheme.dark(
      primary: Color(0xFF8FBEA2),
      onPrimary: Color(0xFF15241B),
      primaryContainer: Color(0xFF28382F),
      onPrimaryContainer: Color(0xFFCAE8D5),
      secondary: Color(0xFFA7AFA8),
      secondaryContainer: Color(0xFF282C29),
      onSecondaryContainer: Color(0xFFF2F4F1),
      tertiary: Color(0xFFE5B58F),
      tertiaryContainer: Color(0xFF3C3028),
      onTertiaryContainer: Color(0xFFFFDCC1),
      surface: Color(0xFF1D201E),
      onSurface: Color(0xFFF2F4F1),
      onSurfaceVariant: Color(0xFFA7AFA8),
      surfaceContainerLowest: Color(0xFF121413),
      surfaceContainerLow: Color(0xFF282C29),
      surfaceContainer: Color(0xFF282C29),
      surfaceContainerHigh: Color(0xFF303632),
      outline: Color(0xFF828E85),
      outlineVariant: Color(0xFF3B423D),
      surfaceTint: Colors.transparent,
      error: Color(0xFFFFB4AC),
      onError: Color(0xFF571917),
      errorContainer: Color(0xFF492827),
      onErrorContainer: Color(0xFFFFD9D4),
      inverseSurface: Color(0xFFEFF1EF),
      onInverseSurface: Color(0xFF191C1B),
      inversePrimary: AppColors.brandForest,
    ),
    const Color(0xFF121413),
  );

  static ThemeData _build(ColorScheme scheme, Color background) {
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final type = base.textTheme;
    const figures = [FontFeature.tabularFigures()];
    final text = type.copyWith(
      displaySmall: type.displaySmall?.copyWith(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        fontFeatures: figures,
      ),
      headlineMedium: type.headlineMedium?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: type.headlineSmall?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: type.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: type.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: type.bodyLarge?.copyWith(fontSize: 16),
      bodyMedium: type.bodyMedium?.copyWith(fontSize: 14, height: 1.35),
      bodySmall: type.bodySmall?.copyWith(fontSize: 13, height: 1.3),
      labelLarge: type.labelLarge?.copyWith(fontSize: 14),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    final input = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: scheme.outline),
    );
    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: background,
      canvasColor: scheme.surface,
      dividerColor: scheme.outlineVariant,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        titleTextStyle: text.headlineSmall?.copyWith(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: shape,
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surface,
        helperMaxLines: 3,
        errorMaxLines: 3,
        border: input,
        enabledBorder: input,
        focusedBorder: input.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: input.copyWith(
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: input.copyWith(
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        minVerticalPadding: 8,
      ),
      chipTheme: ChipThemeData(
        shape: shape,
        side: BorderSide(color: scheme.outlineVariant),
        backgroundColor: scheme.surface,
        selectedColor: scheme.primaryContainer,
        checkmarkColor: scheme.onPrimaryContainer,
        labelStyle: text.bodyMedium?.copyWith(color: scheme.onSurface),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: shape,
          minimumSize: const Size(48, 48),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: shape,
          minimumSize: const Size(48, 48),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: shape,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: shape,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: shape,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return text.labelMedium?.copyWith(
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: shape,
      ),
    );
  }
}
