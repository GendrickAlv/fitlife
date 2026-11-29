import 'package:material_ui/material_ui.dart';

class SummaryItem {
  const SummaryItem(this.label, this.value);

  final String label;
  final String value;
}

/// Una sola superficie para los totales del período.
class SummaryTiles extends StatelessWidget {
  const SummaryTiles({super.key, required this.items});

  final List<SummaryItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide =
                constraints.maxWidth >= 230 &&
                MediaQuery.textScalerOf(context).scale(16) <= 22;
            final width = wide
                ? (constraints.maxWidth - 12) / 2
                : constraints.maxWidth;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final item in items)
                  SizedBox(
                    width: width,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.label, style: theme.textTheme.bodyMedium),
                        Text(item.value, style: theme.textTheme.titleLarge),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
