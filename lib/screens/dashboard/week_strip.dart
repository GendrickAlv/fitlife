import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import 'dashboard_metrics.dart';

/// Siete días de calendario con estados de fecha y actividad independientes.
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.today,
    required this.selected,
    required this.activeDays,
    required this.onSelected,
    required this.onPickDate,
  });

  final DateTime today;
  final DateTime selected;
  final Set<String> activeDays;
  final ValueChanged<DateTime> onSelected;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = dashboardWeek(selected);
    final thisWeek = DateUtilsX.isSameDay(
      days.first,
      DateUtilsX.startOfWeek(today),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                thisWeek
                    ? 'Esta semana'
                    : '${DateFormat.MMMd('es').format(days.first)} – ${DateFormat.MMMd('es').format(days.last)}',
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Elegir fecha',
              onPressed: onPickDate,
              icon: const Icon(Icons.calendar_month_outlined),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final cellWidth = math.max(48.0, constraints.maxWidth / 7);
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final (index, date) in days.indexed)
                    SizedBox(
                      width: cellWidth,
                      child: _WeekDay(
                        date: date,
                        initial: 'LMWJVSD'[index],
                        activity: activeDays.contains(DateUtilsX.dayKey(date)),
                        today: DateUtilsX.isSameDay(today, date),
                        selected: DateUtilsX.isSameDay(selected, date),
                        onPressed: date.isAfter(today)
                            ? null
                            : () => onSelected(date),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _WeekDay extends StatelessWidget {
  const _WeekDay({
    required this.date,
    required this.initial,
    required this.activity,
    required this.today,
    required this.selected,
    required this.onPressed,
  });

  final DateTime date;
  final String initial;
  final bool activity;
  final bool today;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final disabled = onPressed == null;
    final fg = disabled
        ? scheme.onSurfaceVariant
        : activity
        ? Colors.white
        : scheme.onSurface;
    final label = [
      DateFormat.MMMMEEEEd('es').format(date),
      if (today) 'hoy',
      if (disabled)
        'fecha futura'
      else if (activity)
        'actividad registrada'
      else
        'sin actividad registrada',
    ].join(', ');
    final radius = BorderRadius.circular(10);
    return Semantics(
      key: ValueKey('week-day-${DateUtilsX.dayKey(date)}'),
      button: true,
      enabled: !disabled,
      selected: selected,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: activity && !disabled
                      ? AppColors.brandForest
                      : disabled
                      ? scheme.surface
                      : scheme.surfaceContainerLow,
                  borderRadius: radius,
                  border: selected
                      ? Border.all(color: scheme.onSurface, width: 2)
                      : disabled
                      ? Border.all(color: scheme.outlineVariant)
                      : null,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        initial,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: fg,
                          fontWeight: activity
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${date.day}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: fg,
                          fontWeight: activity || selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          decoration: today ? TextDecoration.underline : null,
                          decorationColor: fg,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
