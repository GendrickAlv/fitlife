import 'package:material_ui/material_ui.dart';

typedef ChartValue = ({String label, String value});

/// Alternativa textual de los mismos valores mostrados en un gráfico.
class ChartValues extends StatelessWidget {
  const ChartValues({
    super.key,
    required this.values,
    this.label = 'Ver valores',
  });

  final List<ChartValue> values;
  final String label;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    return ExpansionTile(
      key: PageStorageKey<String>('chart-values-$label'),
      title: Text(label),
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 8),
      children: [
        for (final item in values)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: MergeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(item.label, style: text.bodyMedium)),
                  const SizedBox(width: 12),
                  Flexible(child: Text(item.value, style: text.titleMedium)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
