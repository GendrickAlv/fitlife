import '../../core/constants.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/activity.dart';
import '../../data/models/weight_entry.dart';

/// Calcula la racha de días consecutivos con al menos una actividad.
///
/// La racha termina hoy; si hoy todavía no hay actividad, se cuenta desde
/// ayer (para no perder la racha antes de entrenar). [today] permite fijar la
/// fecha de referencia en tests.
int activeDayStreak(Iterable<Activity> activities, {DateTime? today}) {
  final days = <String>{for (final a in activities) DateUtilsX.dayKey(a.date)};
  if (days.isEmpty) return 0;
  var cursor = DateUtilsX.startOfDay(today ?? DateTime.now());
  if (!days.contains(DateUtilsX.dayKey(cursor))) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  var streak = 0;
  while (days.contains(DateUtilsX.dayKey(cursor))) {
    streak++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  return streak;
}

/// Saludo según la hora del día.
String greetingForHour(int hour) {
  if (hour < 6) return 'Buenas noches';
  if (hour < 13) return 'Buenos días';
  if (hour < 20) return 'Buenas tardes';
  return 'Buenas noches';
}

String dashboardGreeting(int hour, String profileName) {
  final name = profileName.trim();
  final greeting = greetingForHour(hour);
  return name.isEmpty || name == Defaults.profileName
      ? greeting
      : '$greeting, $name';
}

List<DateTime> dashboardWeek(DateTime selectedDate) {
  final monday = DateUtilsX.startOfWeek(selectedDate);
  return List.generate(
    7,
    (day) => DateTime(monday.year, monday.month, monday.day + day),
  );
}

double? goalFraction(num amount, num goal) =>
    goal.isFinite && goal > 0 && amount.isFinite
    ? (amount / goal).clamp(0.0, 1.0).toDouble()
    : null;

WeightEntry? latestWeightThrough(List<WeightEntry> entries, DateTime day) {
  final end = DateUtilsX.endOfDayExclusive(day);
  return entries
      .where(
        (entry) =>
            entry.date.isBefore(end) &&
            entry.weightKg.isFinite &&
            entry.weightKg > 0,
      )
      .firstOrNull;
}
