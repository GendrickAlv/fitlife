import 'package:material_ui/material_ui.dart';

import '../../features/wellness/models/wellness_tip.dart';

/// Tarjeta compacta del consejo del día en la parte superior de Hoy.
///
/// Presenta dos objetivos táctiles independientes (>= 48 dp):
/// - «Ver todos» abre el catálogo completo de Bienestar.
/// - El título del consejo abre la ficha completa con sus fuentes.
class CompactWellnessTipCard extends StatelessWidget {
  const CompactWellnessTipCard({
    super.key,
    required this.tip,
    required this.onOpenDetail,
    required this.onOpenCatalog,
  });

  final WellnessTip tip;
  final VoidCallback onOpenDetail;
  final VoidCallback onOpenCatalog;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(12);

    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 6, 0),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(
                  'Consejo del día',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: onOpenCatalog,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    tapTargetSize: MaterialTapTargetSize.padded,
                  ),
                  child: const Text('Ver todos'),
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: 'Consejo del día: ${tip.title}',
            child: InkWell(
              key: const ValueKey('compact_wellness_tip_action'),
              onTap: onOpenDetail,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 12, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: ExcludeSemantics(
                          child: Text(
                            tip.title,
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ExcludeSemantics(
                        child: Icon(
                          Icons.chevron_right,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
