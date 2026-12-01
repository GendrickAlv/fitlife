import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/mutation_result.dart';
import '../../core/constants.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/challenge.dart';
import '../../providers/activity_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/hydration_provider.dart';
import '../../providers/step_provider.dart';
import '../../widgets/app_snack.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/fit_life_layout.dart';
import 'challenge_form_screen.dart';

/// Retos y su progreso derivado de los registros de la semana.
class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  Future<void> _openForm(
    BuildContext context, {
    Challenge? challenge,
    Challenge? template,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) =>
            ChallengeFormScreen(challenge: challenge, template: template),
      ),
    );
  }

  Future<void> _delete(BuildContext context, Challenge challenge) async {
    final id = challenge.id;
    if (id == null) return;
    final ok = await ConfirmDialog.show(
      context,
      'Eliminar desafío',
      '¿Eliminar «${challenge.title}»?',
    );
    if (!ok || !context.mounted) return;
    final provider = context.read<ChallengeProvider>();
    final result = await provider.delete(id);
    if (!context.mounted) return;
    if (result == MutationResult.saved) {
      AppSnack.success(context, 'Desafío eliminado');
    } else {
      AppSnack.error(
        context,
        provider.error ??
            'No se pudo confirmar el cambio. Recarga los desafíos.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChallengeProvider>();
    final activities = context.watch<ActivityProvider>();
    final hydration = context.watch<HydrationProvider>();
    final steps = context.watch<StepProvider>();
    final theme = Theme.of(context);
    final now = DateTime.now();
    final week = DateUtilsX.startOfWeek(now);
    final sunday = DateTime(week.year, week.month, week.day + 6);
    final current = provider.currentWeekChallenges;
    final future = provider.challenges
        .where((c) => DateUtilsX.startOfDay(c.weekStart).isAfter(week))
        .toList();

    double? progress(Challenge challenge) {
      if (challenge.type == ChallengeType.calories) return null;
      final unavailable = switch (challenge.type) {
        ChallengeType.workouts || ChallengeType.minutes =>
          activities.error != null || activities.isLoading,
        ChallengeType.calories => true,
        ChallengeType.water => hydration.error != null || hydration.isLoading,
        ChallengeType.steps => steps.error != null || steps.isLoading,
      };
      return unavailable
          ? null
          : provider.progressFor(
              challenge,
              activities: activities,
              hydration: hydration,
              steps: steps,
            );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Desafíos semanales')),
      body: PageWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(
              '${Fmt.date(week)} – ${Fmt.date(sunday)}',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add),
              label: const Text('Nuevo desafío'),
            ),
            const SizedBox(height: 16),
            if (provider.error != null)
              LoadNotice(
                message: 'No se pudieron actualizar los desafíos.',
                onRetry: provider.load,
              )
            else if (provider.isLoading && provider.challenges.isEmpty)
              const LoadingNotice(label: 'Cargando desafíos')
            else if (provider.challenges.isEmpty)
              const EmptyState(
                icon: Icons.emoji_events_outlined,
                title: 'Aún no tienes desafíos',
                message: 'Puedes crear uno o elegir una sugerencia.',
              )
            else ...[
              if (current.isEmpty) const Text('Sin desafíos para esta semana.'),
              for (final group in [
                (label: 'Esta semana', entries: current),
                (label: 'Próximas semanas', entries: future),
                (label: 'Semanas anteriores', entries: provider.pastChallenges),
              ])
                if (group.entries.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Semantics(
                    header: true,
                    child: Text(group.label, style: theme.textTheme.titleLarge),
                  ),
                  for (final challenge in group.entries)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _ChallengeRow(
                        challenge: challenge,
                        value: progress(challenge),
                        onEdit: () => _openForm(context, challenge: challenge),
                        onDelete: () => _delete(context, challenge),
                      ),
                    ),
                ],
            ],
            const SizedBox(height: 20),
            Semantics(
              header: true,
              child: Text('Sugerencias', style: theme.textTheme.titleLarge),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (label, type, target) in _suggestions)
                  OutlinedButton(
                    onPressed: () => _openForm(
                      context,
                      template: Challenge(
                        title: label,
                        type: type,
                        target: target,
                        weekStart: week,
                        createdAt: now,
                      ),
                    ),
                    child: Text(label),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static const _suggestions = <(String, ChallengeType, double)>[
    ('4 entrenamientos', ChallengeType.workouts, 4),
    ('15 L de agua', ChallengeType.water, 15),
    ('50.000 pasos', ChallengeType.steps, 50000),
    ('150 minutos activos', ChallengeType.minutes, 150),
  ];
}

class _ChallengeRow extends StatelessWidget {
  const _ChallengeRow({
    required this.challenge,
    required this.value,
    required this.onEdit,
    required this.onDelete,
  });

  final Challenge challenge;
  final double? value;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final result = value;
    final decimals = challenge.type == ChallengeType.water ? 1 : 0;
    final isLegacyCalories = challenge.type == ChallengeType.calories;
    final unit = challenge.type.unit;
    final range = DateUtilsX.startOfWeek(challenge.weekStart);
    final end = DateTime(range.year, range.month, range.day + 6);
    final target = Fmt.decimal(challenge.target, maxDecimals: decimals);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(challenge.title, style: theme.textTheme.titleMedium),
            Text(
              '${Fmt.date(range)} – ${Fmt.date(end)}',
              style: theme.textTheme.bodySmall,
            ),
            if (challenge.description.isNotEmpty) Text(challenge.description),
            const SizedBox(height: 8),
            if (isLegacyCalories) ...[
              Text('Meta · $target $unit (registro manual anterior)'),
              const Text('Reto anterior sin estimación disponible.'),
            ] else if (result == null) ...[
              Text('Meta · $target $unit'),
              const Text('Progreso temporalmente no disponible.'),
            ] else ...[
              Text(
                '${Fmt.decimal(result, maxDecimals: decimals)} / $target $unit',
              ),
              if (challenge.target.isFinite && challenge.target > 0) ...[
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: (result / challenge.target).clamp(0.0, 1.0),
                  color: theme.colorScheme.primary,
                  minHeight: 5,
                ),
              ],
            ],
            Wrap(
              children: [
                TextButton(onPressed: onEdit, child: const Text('Editar')),
                TextButton(onPressed: onDelete, child: const Text('Eliminar')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
