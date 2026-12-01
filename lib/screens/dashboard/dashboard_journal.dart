import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/routes.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/formatters.dart';
import '../../providers/activity_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/hydration_provider.dart';
import '../../providers/step_provider.dart';
import '../../widgets/fit_life_layout.dart';
import '../history/activity_form_screen.dart';
import 'dashboard_metrics.dart';

class DashboardJournal extends StatelessWidget {
  const DashboardJournal({super.key, required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final activities = context.watch<ActivityProvider>();
    final challenges = context.watch<ChallengeProvider>();
    final hydration = context.watch<HydrationProvider>();
    final steps = context.watch<StepProvider>();
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context).textTheme;
    final week = DateUtilsX.startOfWeek(date);
    final first = challenges.challenges
        .where((challenge) => DateUtilsX.isSameDay(challenge.weekStart, week))
        .firstOrNull;
    final dayActivities = activities.activities
        .where((entry) => DateUtilsX.isSameDay(entry.date, date))
        .take(3);
    final progress =
        first == null ||
            first.type == ChallengeType.calories ||
            activities.error != null ||
            hydration.error != null ||
            steps.error != null
        ? null
        : challenges.progressFor(
            first,
            activities: activities,
            hydration: hydration,
            steps: steps,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(color: scheme.outlineVariant),
        Semantics(
          header: true,
          child: Text('Retos de la semana', style: theme.titleLarge),
        ),
        if (challenges.error != null)
          LoadNotice(
            message: 'No se pudieron cargar los retos.',
            onRetry: challenges.load,
          )
        else if (challenges.isLoading && first == null)
          const Text('Cargando retos…')
        else if (first != null) ...[
          const SizedBox(height: 8),
          Text(first.title, style: theme.titleMedium),
          if (first.type == ChallengeType.calories)
            const Text('Reto anterior sin estimación disponible.')
          else if (progress != null && first.target > 0) ...[
            Text(
              '${Fmt.decimal(progress)} de ${Fmt.decimal(first.target)} ${first.type.unit}',
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: goalFraction(progress, first.target),
            ),
          ],
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.challenges),
            child: Text(
              first == null && challenges.error == null
                  ? 'Crear desafío'
                  : 'Ver retos',
            ),
          ),
        ),
        if (activities.error == null &&
            !activities.isLoading &&
            dayActivities.isNotEmpty) ...[
          const SizedBox(height: 12),
          Semantics(
            header: true,
            child: Text('Actividad del día', style: theme.titleLarge),
          ),
          for (final entry in dayActivities)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(entry.title),
              subtitle: Text('${Fmt.integer(entry.durationMinutes)} min'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ActivityFormScreen(activity: entry),
                ),
              ),
            ),
        ],
      ],
    );
  }
}
