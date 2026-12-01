import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'formatters.dart';
import 'validators.dart';

/// Unidad de visualización y entrada para valores de peso.
///
/// Todos los datos internos en modelos, SQLite, JSON y cálculos (como IMC)
/// permanecen en kilogramos canónicos; la conversión ocurre únicamente en los
/// límites de presentación y entrada.
enum WeightUnit { kg, lb }

/// Factor exacto internacional: 1 libra avoirdupois = 0,45359237 kg.
const double kgPerPound = 0.45359237;

/// Metadatos de presentación y persistencia de [WeightUnit].
extension WeightUnitX on WeightUnit {
  /// Símbolo breve (`kg` o `lb`).
  String get symbol => switch (this) {
    WeightUnit.kg => 'kg',
    WeightUnit.lb => 'lb',
  };

  /// Etiqueta legible para selectores de ajustes.
  String get label => switch (this) {
    WeightUnit.kg => 'Kilogramos (kg)',
    WeightUnit.lb => 'Libras (lb)',
  };

  /// Valor persistido en SharedPreferences.
  String get storageKey => name;

  /// Parsea el valor persistido con [WeightUnit.kg] como valor por defecto.
  static WeightUnit fromStorage(String? raw) =>
      raw == WeightUnit.lb.storageKey ? WeightUnit.lb : WeightUnit.kg;
}

/// Utilidades puras de conversión, formato y validación para peso en kg/lb.
class WeightUnits {
  const WeightUnits._();

  static const _locale = 'es';

  /// Convierte un valor canónico en kilogramos a la [unit] seleccionada.
  static double kgToDisplay(double kg, WeightUnit unit) =>
      unit == WeightUnit.kg ? kg : kg / kgPerPound;

  /// Convierte un valor introducido en [unit] a kilogramos canónicos.
  static double displayToKg(double value, WeightUnit unit) =>
      unit == WeightUnit.kg ? value : value * kgPerPound;

  /// Formatea un peso canónico [kg] con 1 decimal y sufijo (`75,0 kg` / `165,3 lb`).
  static String formatWeight(double kg, WeightUnit unit) {
    final value = kgToDisplay(kg, unit);
    return '${NumberFormat('#,##0.0', _locale).format(value)} ${unit.symbol}';
  }

  /// Formatea un valor ya convertido a [unit] (p. ej. coordenada Y de un gráfico).
  static String formatDisplayValue(double displayValue, WeightUnit unit) =>
      '${NumberFormat('#,##0.0', _locale).format(displayValue)} ${unit.symbol}';

  /// Formatea una carga de ejercicio (hasta 2 decimales sin ceros sobrantes).
  static String formatLoad(double kg, WeightUnit unit) {
    final value = kgToDisplay(kg, unit);
    return '${Fmt.decimal(value, maxDecimals: 2)} ${unit.symbol}';
  }

  /// Formatea un delta de peso canónico [deltaKg] con signo neutral (`−` / `+`).
  static String formatSignedDelta(double deltaKg, WeightUnit unit) {
    final display = kgToDisplay(deltaKg, unit);
    if (display.abs() < 0.05) return formatWeight(0, unit);
    final sign = display < 0 ? '−' : '+';
    return '$sign${formatWeight(deltaKg.abs(), unit)}';
  }

  /// Formatea un valor canónico [kg] para precargar un campo de texto en [unit].
  ///
  /// Usa coma decimal en español y evita notación científica o ceros finales
  /// innecesarios. No debe usarse para sobrescribir el valor canónico si el
  /// usuario no modificó el texto del campo.
  static String formatInput(double kg, WeightUnit unit, {int maxDecimals = 1}) {
    final value = kgToDisplay(kg, unit);
    final rounded = double.parse(value.toStringAsFixed(maxDecimals));
    if (rounded == rounded.roundToDouble()) {
      return rounded.toInt().toString();
    }
    var text = rounded.toStringAsFixed(maxDecimals);
    while (text.contains('.') && text.endsWith('0')) {
      text = text.substring(0, text.length - 1);
    }
    if (text.endsWith('.')) {
      text = text.substring(0, text.length - 1);
    }
    return text.replaceAll('.', ',');
  }

  /// Resuelve el valor canónico en kg al guardar un formulario de peso.
  ///
  /// Si el texto coincide con [initialFormatted] (sin edición por parte del
  /// usuario), devuelve [originalKg] exacto sin deriva por redondeo visual.
  static double? resolveCanonicalKg({
    required String rawText,
    required WeightUnit unit,
    double? originalKg,
    String? initialFormatted,
  }) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) return null;
    if (originalKg != null &&
        initialFormatted != null &&
        trimmed == initialFormatted.trim()) {
      return originalKg;
    }
    final parsed = Validators.parseNumber(trimmed);
    if (parsed == null || !parsed.isFinite) return null;
    return displayToKg(parsed, unit);
  }

  /// Valida un peso introducido en [unit] frente a los límites canónicos en kg.
  ///
  /// Los mensajes de error se expresan en la [unit] seleccionada.
  static FormFieldValidator<String> validator({
    required WeightUnit unit,
    required double minKg,
    required double maxKg,
    bool optional = false,
    double? originalKg,
    String? initialFormatted,
  }) {
    return (v) {
      final trimmed = v?.trim() ?? '';
      if (trimmed.isEmpty) {
        return optional ? null : 'Introduce un número';
      }
      final kg = resolveCanonicalKg(
        rawText: trimmed,
        unit: unit,
        originalKg: originalKg,
        initialFormatted: initialFormatted,
      );
      if (kg == null || !kg.isFinite) return 'Número no válido';
      // Tolerancia mínima de coma flotante (1e-6 kg) en los bordes.
      if (kg < minKg - 1e-6 || kg > maxKg + 1e-6) {
        final minLabel = Fmt.decimal(kgToDisplay(minKg, unit), maxDecimals: 1);
        final maxLabel = Fmt.decimal(kgToDisplay(maxKg, unit), maxDecimals: 1);
        return 'Debe estar entre $minLabel y $maxLabel ${unit.symbol}';
      }
      return null;
    };
  }
}
