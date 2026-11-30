import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../widgets/empty_state.dart';
import '../../../widgets/fit_life_layout.dart';
import '../../../widgets/section_header.dart';
import '../models/wellness_category.dart';
import '../models/wellness_tip.dart';
import '../widgets/wellness_illustration.dart';

/// Pantalla de detalle de un consejo de bienestar con su fuente y aplicabilidad.
class WellnessTipDetailScreen extends StatelessWidget {
  const WellnessTipDetailScreen({super.key, required this.tip});

  final WellnessTip tip;

  Future<void> _copySourceUrl(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: tip.sourceUrl));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Enlace de la fuente copiado')),
      );
  }

  @override
  Widget build(BuildContext context) {
    if (!tip.hasApprovedSource) {
      return Scaffold(
        appBar: AppBar(title: const Text('Bienestar')),
        body: const PageWidth(
          child: EmptyState(
            icon: Icons.verified_user_outlined,
            title: 'Contenido no disponible',
            message:
                'Este consejo no cuenta con una fuente científica aprobada completa.',
          ),
        ),
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = tip.category.accentColor(context);

    return Scaffold(
      appBar: AppBar(title: Text(tip.category.label)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: PageWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WellnessIllustration(category: tip.category, size: 64),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(tip.category.icon, size: 16, color: accent),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                tip.category.label,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: accent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Semantics(
                          header: true,
                          child: Text(
                            tip.title,
                            style: theme.textTheme.headlineSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(tip.summary, style: theme.textTheme.bodyLarge),
              const SectionHeader(title: 'Puntos clave'),
              ...tip.keyPoints.map(
                (point) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Icon(Icons.circle, size: 7, color: accent),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(point, style: theme.textTheme.bodyMedium),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tip.guidance,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SectionHeader(title: 'Aplicabilidad y límites'),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tip.applicability, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 8),
                    Text(
                      'Contenido educativo de consulta sin conexión; no sustituye valoración médica ni nutricional individualizada.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SectionHeader(title: 'Fuente científica'),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SourceRow(
                      label: 'Fuente primaria o revisión',
                      value: tip.primarySource,
                    ),
                    const Divider(height: 20),
                    _SourceRow(label: 'Institución', value: tip.institution),
                    const Divider(height: 20),
                    _SourceRow(
                      label: 'Fecha de consulta / revisión',
                      value: tip.formattedReviewedDate,
                    ),
                    const Divider(height: 20),
                    Text(
                      'DOI / URL verificada',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SelectableText(
                      tip.sourceUrl,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => _copySourceUrl(context),
                      icon: const Icon(Icons.copy_outlined, size: 18),
                      label: const Text('Copiar enlace'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(value, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
