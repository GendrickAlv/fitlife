import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/training_facets.dart';
import '../../../data/models/exercise_filter.dart';
import '../../../providers/exercise_catalog_provider.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/fit_life_layout.dart';
import 'exercise_detail_screen.dart';
import 'exercise_library_screen.dart';
import 'template_widgets.dart';

/// Contenido de Entrenar › Explorar: buscar ejercicios, elegir modalidad y
/// ver rutinas de ejemplo. Se pinta dentro de la lista de [RoutinesScreen].
class ExploreView extends StatefulWidget {
  const ExploreView({super.key});

  @override
  State<ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<ExploreView> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<ExerciseCatalogProvider>().load(),
    );
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openModality(String id) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ExerciseLibraryScreen(modality: id),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<ExerciseCatalogProvider>();
    final query = _search.text.trim();
    final results = query.isEmpty
        ? const []
        : provider.search(ExerciseFilter(query: query));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            labelText: 'Buscar ejercicios',
            hintText: 'Ej.: pechadas, push-up, plancha',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Limpiar búsqueda',
                    onPressed: () => setState(_search.clear),
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        if (provider.error != null)
          LoadNotice(
            message: 'No se pudo cargar la biblioteca.',
            onRetry: () => provider.load(force: true),
          )
        else if (provider.isLoading && provider.exercises.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (query.isNotEmpty) ...[
          if (results.isEmpty)
            EmptyState(
              icon: Icons.search_off,
              title: 'Sin coincidencias',
              message: 'Prueba con otro nombre o explora por modalidad.',
              actionLabel: 'Limpiar búsqueda',
              onAction: () => setState(_search.clear),
            )
          else ...[
            Semantics(
              liveRegion: true,
              child: Text(
                results.length == 1
                    ? '1 ejercicio'
                    : '${results.length} ejercicios',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            for (final e in results)
              ExerciseRow(
                exercise: e,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ExerciseDetailScreen(exercise: e),
                  ),
                ),
              ),
          ],
        ] else ...[
          Semantics(
            header: true,
            child: Text('Modalidades', style: theme.textTheme.titleLarge),
          ),
          const SizedBox(height: 8),
          _ModalityGrid(onOpen: _openModality, provider: provider),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              'Rutinas de ejemplo',
              style: theme.textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 4),
          for (final t in provider.templates) TemplateRow(template: t),
        ],
      ],
    );
  }
}

class _ModalityGrid extends StatelessWidget {
  const _ModalityGrid({required this.onOpen, required this.provider});

  final ValueChanged<String> onOpen;
  final ExerciseCatalogProvider provider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return LayoutBuilder(
      builder: (context, c) {
        final columns = c.maxWidth / scale >= 420 ? 3 : 2;
        const gap = 8.0;
        final width = (c.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final m in TrainingFacets.modalities.entries)
              SizedBox(
                width: width,
                child: Material(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => onOpen(m.key),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 64),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Icon(
                              TrainingFacets.modalityIcon(m.key),
                              color: AppColors.of(context).training.accent,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    m.value,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    '${provider.countFor(m.key)} ejercicios',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
