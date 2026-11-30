import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/activity_provider.dart';
import '../../providers/hydration_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/weight_provider.dart';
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
  bool _recordsCheckTriggered = false;
  bool _bypassOnError = false;

  Future<void> _retryLoad() async {
    if (!mounted) return;
    final profile = context.read<ProfileProvider>();
    final onboarding = context.read<OnboardingService>();
    if (profile.error != null) {
      await profile.load();
    }
    if (!mounted) return;
    await onboarding.load();
  }

  Future<void> _recheckWithRecords() async {
    if (!mounted) return;
    final activities = context.read<ActivityProvider>();
    final water = context.read<HydrationProvider>();
    final weight = context.read<WeightProvider>();
    final onboarding = context.read<OnboardingService>();
    final hasRecords =
        activities.activities.isNotEmpty ||
        water.entries.isNotEmpty ||
        weight.entries.isNotEmpty;
    if (hasRecords) {
      await onboarding.load(hasExistingRecords: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final onboarding = context.watch<OnboardingService>();
    final profile = context.watch<ProfileProvider>();
    final activities = context.watch<ActivityProvider>();
    final water = context.watch<HydrationProvider>();
    final weight = context.watch<WeightProvider>();

    if (_bypassOnError) {
      return const HomeShell();
    }

    final recordsReady =
        !activities.isLoading && !water.isLoading && !weight.isLoading;

    if (onboarding.initialized &&
        onboarding.shouldShowOnboarding &&
        !_recordsCheckTriggered &&
        recordsReady) {
      _recordsCheckTriggered = true;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _recheckWithRecords(),
      );
    }

    if (!onboarding.initialized && onboarding.error == null) {
      return const _LaunchSplashView();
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
                  LoadNotice(message: error, onRetry: _retryLoad),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => setState(() => _bypassOnError = true),
                    child: const Text('Continuar sin configurar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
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
