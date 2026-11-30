import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'dashboard_reading.dart';

const _targetWidth = 48.0;

class MetricSelector extends StatelessWidget {
  const MetricSelector({
    super.key,
    required this.selected,
    required this.reading,
    required this.onSelected,
  });

  final DashboardMetric selected;
  final DashboardReading reading;
  final ValueChanged<DashboardMetric> onSelected;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 210);
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 8.0;
        final scaler = MediaQuery.textScalerOf(context);
        final stacked = constraints.maxWidth < 312 || scaler.scale(14) > 17.5;
        final expansion = stacked
            ? 0.0
            : constraints.maxWidth - 4 * _targetWidth - 3 * gap;
        final minHeight = stacked
            ? 56.0
            : _expandedHeight(
                context,
                maxTextWidth: math.max(1.0, _targetWidth + expansion - 46),
                scaler: scaler,
              );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: stacked
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                for (final (index, metric)
                    in DashboardMetric.values.indexed) ...[
                  if (index > 0) const SizedBox(width: gap),
                  _MetricButton(
                    metric: metric,
                    reading: reading,
                    selected: metric == selected,
                    availableExpansion: expansion,
                    minHeight: minHeight,
                    duration: duration,
                    onPressed: () => onSelected(metric),
                  ),
                ],
              ],
            ),
            if (stacked) ...[
              const SizedBox(height: 8),
              ExcludeSemantics(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: selected.colors(context).surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: _MetricText(metric: selected, value: reading.value),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  double _expandedHeight(
    BuildContext context, {
    required double maxTextWidth,
    required TextScaler scaler,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final direction = Directionality.of(context);
    double measure(String text, TextStyle? style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
      )..layout(maxWidth: maxTextWidth);
      return painter.height;
    }

    final contentHeight =
        measure(selected.label, textTheme.bodySmall) +
        measure(reading.value, textTheme.titleMedium);
    return math.max(60.0, contentHeight + 16.0);
  }
}

class _MetricButton extends StatelessWidget {
  const _MetricButton({
    required this.metric,
    required this.reading,
    required this.selected,
    required this.availableExpansion,
    required this.minHeight,
    required this.duration,
    required this.onPressed,
  });

  final DashboardMetric metric;
  final DashboardReading reading;
  final bool selected;
  final double availableExpansion;
  final double minHeight;
  final Duration duration;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = metric.colors(context);
    final radius = BorderRadius.circular(12);
    return Semantics(
      key: ValueKey('home-metric-${metric.name}'),
      button: true,
      selected: selected,
      label: metric.label,
      value: selected ? reading.value : null,
      onTap: onPressed,
      excludeSemantics: true,
      child: Tooltip(
        message: metric.label,
        excludeFromSemantics: true,
        child: TweenAnimationBuilder<double>(
          duration: duration,
          curve: Curves.easeOutCubic,
          tween: Tween<double>(end: selected ? 1 : 0),
          builder: (context, part, child) => ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: minHeight,
              minWidth: _targetWidth + availableExpansion * part,
              maxWidth: _targetWidth + availableExpansion * part,
            ),
            child: child,
          ),
          child: Material(
            color: selected ? colors.surface : scheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: selected
                  ? BorderSide(color: colors.accent)
                  : BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final icon = Icon(
                      metric.icon,
                      size: 22,
                      color: selected ? colors.accent : scheme.onSurfaceVariant,
                    );
                    if (!selected || constraints.maxWidth < 106) {
                      return Center(child: icon);
                    }
                    return Row(
                      children: [
                        icon,
                        const SizedBox(width: 8),
                        Expanded(
                          child: _MetricText(
                            metric: metric,
                            value: reading.value,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricText extends StatelessWidget {
  const _MetricText({required this.metric, required this.value});

  final DashboardMetric metric;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(metric.label, style: theme.textTheme.bodySmall),
        Text(value, style: theme.textTheme.titleMedium),
      ],
    );
  }
}
