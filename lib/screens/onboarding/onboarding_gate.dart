import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/activity_provider.dart';
import '../../providers/hydration_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/weight_provider.dart';
import '../../providers/weight_unit_provider.dart';
import '../../services/onboarding_service.dart';
import '../../widgets/fit_life_layout.dart';
import '../shell/home_shell.dart';
import 'onboarding_flow.dart';

/// Resuelve arranque, detección de usuario previo y ruta inicial sin perder datos.
class OnboardingGate extends StatefulWidget {
  const OnboardingGate({super.key});

  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate> {
  bool _resolutionScheduled = false;
  bool _bypassOnError = false;
  bool _retrying = false;

  Future<void> _retryLoad() async {
    if (!mounted || _retrying) return;
    final profile = context.read<ProfileProvider>();
    final activities = context.read<ActivityProvider>();
    final water = context.read<HydrationProvider>();
    final weight = context.read<WeightProvider>();
    final onboarding = context.read<OnboardingService>();

    setState(() => _retrying = true);
    try {
      await Future.wait([
        if (profile.error != null) profile.load(),
        if (activities.error != null) activities.load(),
        if (water.error != null) water.load(),
        if (weight.error != null) weight.load(),
      ]);
      if (mounted && !onboarding.initialized && onboarding.error != null) {
        await onboarding.load(
          hasExistingRecords: _hasRecords(activities, water, weight),
          hasRecordErrors: _hasRecordErrors(activities, water, weight),
          recordsLoaded: _recordsFinished(activities, water, weight),
        );
      }
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  bool _hasRecords(
    ActivityProvider activities,
    HydrationProvider water,
    WeightProvider weight,
  ) =>
      activities.activities.isNotEmpty ||
      water.entries.isNotEmpty ||
      weight.entries.isNotEmpty;

  bool _hasRecordErrors(
    ActivityProvider activities,
    HydrationProvider water,
    WeightProvider weight,
  ) => activities.error != null || water.error != null || weight.error != null;

  bool _recordsFinished(
    ActivityProvider activities,
    HydrationProvider water,
    WeightProvider weight,
  ) => !activities.isLoading && !water.isLoading && !weight.isLoading;

  Future<void> _resolveRecords() async {
    _resolutionScheduled = false;
    if (!mounted) return;
    final activities = context.read<ActivityProvider>();
    final water = context.read<HydrationProvider>();
    final weight = context.read<WeightProvider>();
    final onboarding = context.read<OnboardingService>();

    if (!onboarding.awaitingRecords) return;

    final hasRecords = _hasRecords(activities, water, weight);
    final finished = _recordsFinished(activities, water, weight);
    if (!hasRecords && !finished) return;

    await onboarding.resolveRecords(
      hasExistingRecords: hasRecords,
      hasRecordErrors:
          !hasRecords && _hasRecordErrors(activities, water, weight),
      recordsLoaded: finished,
    );
  }

  @override
  Widget build(BuildContext context) {
    final onboarding = context.watch<OnboardingService>();
    final profile = context.watch<ProfileProvider>();
    final activities = context.watch<ActivityProvider>();
    final water = context.watch<HydrationProvider>();
    final weight = context.watch<WeightProvider>();
    final unitLoading = context.select<WeightUnitProvider?, bool>(
      (provider) => provider?.isLoading ?? false,
    );

    if (unitLoading) return const _LaunchSplashView();

    if (_bypassOnError) {
      return const HomeShell();
    }

    final hasRecords = _hasRecords(activities, water, weight);
    final recordsFinished = _recordsFinished(activities, water, weight);

    if (onboarding.awaitingRecords &&
        !onboarding.isLoading &&
        (hasRecords || recordsFinished) &&
        !_resolutionScheduled) {
      _resolutionScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _resolveRecords());
    }

    final error = onboarding.error ?? profile.error;
    if (error != null && !onboarding.initialized) {
      return Scaffold(
        body: SafeArea(
          child: PageWidth(
            maxWidth: 520,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Image.asset(
                      Theme.of(context).brightness == Brightness.dark
                          ? 'assets/branding/fitlife_symbol_dark.png'
                          : 'assets/branding/fitlife_symbol_light.png',
                      width: 56,
                      height: 56,
                      semanticLabel: 'FitLife',
                    ),
                  ),
                  const SizedBox(height: 24),
                  LoadNotice(
                    message: error,
                    onRetry: _retrying ? null : _retryLoad,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _retrying
                        ? null
                        : () => setState(() => _bypassOnError = true),
                    child: const Text('Continuar sin configurar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (!onboarding.initialized ||
        (onboarding.shouldShowOnboarding && profile.isLoading)) {
      return const _LaunchSplashView();
    }

    if (onboarding.shouldShowOnboarding) {
      return const OnboardingFlow();
    }
    return const HomeShell();
  }
}

class _LaunchSplashView extends StatelessWidget {
  const _LaunchSplashView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandForest,
      body: Center(
        child: Image.asset(
          'assets/branding/fitlife_symbol_dark.png',
          width: 72,
          height: 72,
          semanticLabel: 'FitLife',
        ),
      ),
    );
  }
}
