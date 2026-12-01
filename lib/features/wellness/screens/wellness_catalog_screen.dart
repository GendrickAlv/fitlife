import 'package:material_ui/material_ui.dart';

import '../../../widgets/empty_state.dart';
import '../../../widgets/fit_life_layout.dart';
import '../../../widgets/section_header.dart';
import '../data/wellness_catalog.dart';
import '../models/wellness_category.dart';
import '../models/wellness_tip.dart';
import '../widgets/featured_wellness_card.dart';
import '../widgets/wellness_tip_card.dart';
import 'wellness_tip_detail_screen.dart';

/// Catálogo educativo de bienestar 100 % offline con filtros y consejo del día.
class WellnessCatalogScreen extends StatefulWidget {
  const WellnessCatalogScreen({
    super.key,
    this.currentDate,
    this.tips,
    this.initialCategory,
  });

  /// Fecha inyectable para seleccionar de forma determinista el consejo del día.
  final DateTime? currentDate;

  /// Lista opcional de consejos (por defecto usa [WellnessCatalog.rawEntries]).
  final List<WellnessTip>? tips;

  /// Categoría inicial seleccionada (opcional).
  final WellnessCategory? initialCategory;

  @override
  State<WellnessCatalogScreen> createState() => _WellnessCatalogScreenState();
}

class _WellnessCatalogScreenState extends State<WellnessCatalogScreen> {
  WellnessCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  void _openDetail(WellnessTip tip) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WellnessTipDetailScreen(tip: tip),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final approvedAll = WellnessCatalog.approvedTips(widget.tips);
    final featuredTip = WellnessCatalog.featuredTipForDate(
      clock: widget.currentDate,
      entries: approvedAll,
    );
    final filteredTips = WellnessCatalog.byCategory(
      _selectedCategory,
      entries: approvedAll,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Bienestar')),
      body: approvedAll.isEmpty
          ? const PageWidth(
              child: EmptyState(
                icon: Icons.menu_book_outlined,
                title: 'Sin consejos aprobados',
                message: 'No hay contenido educativo con fuente científica verificada disponible.',
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: PageWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.offline_pin_outlined,
                            size: 20,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Guía educativa disponible sin conexión. Información general con fuentes verificadas; no prescribe tratamientos ni dietas.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (featuredTip != null) ...[
                      const SectionHeader(title: 'Consejo del día'),
                      FeaturedWellnessCard(
                        tip: featuredTip,
                        onTap: () => _openDetail(featuredTip),
                      ),
                    ],
                    const SectionHeader(title: 'Explorar por categoría'),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final compactChips =
                            MediaQuery.textScalerOf(context).scale(14) > 20;
                        final maxLabelWidth = (constraints.maxWidth - 48).clamp(
                          120.0,
                          600.0,
                        );
                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilterChip(
                              materialTapTargetSize:
                                  MaterialTapTargetSize.padded,
                              label: const Text('Todos'),
                              selected: _selectedCategory == null,
                              onSelected: (_) {
                                setState(() => _selectedCategory = null);
                              },
                            ),
                            for (final category in WellnessCategory.values)
                              FilterChip(
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                                avatar: compactChips
                                    ? null
                                    : Icon(category.icon, size: 18),
                                label: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: maxLabelWidth,
                                  ),
                                  child: Text(category.label),
                                ),
                                selected: _selectedCategory == category,
                                onSelected: (_) {
                                  setState(() {
                                    _selectedCategory =
                                        _selectedCategory == category
                                        ? null
                                        : category;
                                  });
                                },
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    if (filteredTips.isEmpty)
                      EmptyState(
                        icon: Icons.filter_list_off,
                        title: 'Sin consejos en esta categoría',
                        message:
                            'No hay entradas aprobadas para el filtro elegido.',
                        actionLabel: 'Ver todos',
                        onAction: () =>
                            setState(() => _selectedCategory = null),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredTips.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, index) {
                          final tip = filteredTips[index];
                          return WellnessTipCard(
                            tip: tip,
                            onTap: () => _openDetail(tip),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
