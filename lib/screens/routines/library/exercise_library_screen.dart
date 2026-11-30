import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/training_facets.dart';
import '../../../data/models/catalog_exercise.dart';
import '../../../data/models/exercise_filter.dart';
import '../../../providers/exercise_catalog_provider.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/fit_life_layout.dart';
import '../filter_chip_bar.dart';
import 'exercise_detail_screen.dart';
import 'template_widgets.dart';

/// Biblioteca de ejercicios con búsqueda y filtros.
///
/// - Exploración: abre fichas y, si hay [modality], muestra también sus
///   plantillas en la pestaña Rutinas.
/// - Selección ([selectionMode]): permite marcar varios ejercicios y devuelve
///   `List<CatalogExercise>` con `pop`. No guarda nada por sí misma.
class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({
    super.key,
    this.modality,
    this.initialQuery = '',
    this.selectionMode = false,
    this.alreadyInRoutine = const {},
  });

  final String? modality;
  final String initialQuery;
  final bool selectionMode;

  /// IDs de catálogo que ya están en la rutina que se edita.
  final Set<String> alreadyInRoutine;

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  late final TextEditingController _search;
  late ExerciseFilter _filter;
  final _selected = <String, CatalogExercise>{};

  bool get _showTemplates => widget.modality != null && !widget.selectionMode;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: widget.initialQuery);
    _filter = ExerciseFilter(
      modality: widget.modality,
      query: widget.initialQuery,
    );
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<ExerciseCatalogProvider>().load(),
    );
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _set(ExerciseFilter f) => setState(() => _filter = f);

  void _toggle(CatalogExercise e) => setState(() {
    if (_selected.remove(e.id) == null) _selected[e.id] = e;
  });

  Future<void> _openDetail(CatalogExercise e) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ExerciseDetailScreen(
          exercise: e,
          selected: widget.selectionMode ? _selected.containsKey(e.id) : null,
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (result) {
        _selected[e.id] = e;
      } else {
        _selected.remove(e.id);
      }
    });
  }

  String get _title => widget.selectionMode
      ? 'Elegir ejercicios'
      : widget.modality == null
      ? 'Ejercicios'
      : TrainingFacets.modalities[widget.modality]!;

  @override
  Widget build(BuildContext context) {
    final list = _exerciseList(context);
    if (!_showTemplates) {
      return Scaffold(
        appBar: AppBar(title: Text(_title)),
        bottomNavigationBar: _selectionBar(context),
        body: list,
      );
    }
    final templates = context.watch<ExerciseCatalogProvider>().templatesFor(
      widget.modality,
    );
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_title),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Ejercicios'),
              Tab(text: 'Rutinas'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            list,
            PageWidth(
              child: templates.isEmpty
                  ? const EmptyState(
                      icon: Icons.list_alt,
                      title: 'Sin rutinas de ejemplo',
                      message: 'Esta modalidad aún no tiene plantillas.',
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      children: [
                        for (final t in templates) TemplateRow(template: t),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget? _selectionBar(BuildContext context) {
    if (!widget.selectionMode) return null;
    final n = _selected.length;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton.icon(
          onPressed: n == 0
              ? null
              : () => Navigator.of(context).pop(_selected.values.toList()),
          icon: const Icon(Icons.playlist_add),
          label: Text(
            n == 0
                ? 'Selecciona ejercicios'
                : n == 1
                ? 'Añadir 1 ejercicio'
                : 'Añadir $n ejercicios',
          ),
        ),
      ),
    );
  }

  Widget _exerciseList(BuildContext context) {
    final provider = context.watch<ExerciseCatalogProvider>();
    final results = provider.search(_filter);
    return PageWidth(
      child: ListView.builder(
        key: PageStorageKey(
          'library-${widget.modality}-${widget.selectionMode}',
        ),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: results.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) return _controls(context, provider, results.length);
          final e = results[i - 1];
          return ExerciseRow(
            exercise: e,
            onTap: () => _openDetail(e),
            selectionMode: widget.selectionMode,
            selected: _selected.containsKey(e.id),
            inRoutine: widget.alreadyInRoutine.contains(e.id),
            onToggle: () => _toggle(e),
          );
        },
      ),
    );
  }

  Widget _controls(
    BuildContext context,
    ExerciseCatalogProvider provider,
    int count,
  ) {
    final theme = Theme.of(context);
    final m = _filter.modality;
    final primaryChips = <FilterChipSpec>[];
    if (m == 'strength' || m == 'calisthenics' || m == null) {
      for (final g in TrainingFacets.muscleGroups.entries) {
        primaryChips.add(
          FilterChipSpec(
            label: g.value.$1,
            selected: _filter.muscleGroup == g.key,
            onTap: () => _set(
              _filter.muscleGroup == g.key
                  ? _filter.copyWith(clearMuscleGroup: true)
                  : _filter.copyWith(muscleGroup: g.key),
            ),
          ),
        );
      }
    } else if (m == 'yoga' || m == 'mobility') {
      for (final r in TrainingFacets.bodyRegions.entries) {
        primaryChips.add(
          FilterChipSpec(
            label: r.value,
            selected: _filter.bodyRegion == r.key,
            onTap: () => _set(
              _filter.bodyRegion == r.key
                  ? _filter.copyWith(clearBodyRegion: true)
                  : _filter.copyWith(bodyRegion: r.key),
            ),
          ),
        );
      }
    } else if (m == 'hiit') {
      for (final id in const ['low_impact', 'high_impact']) {
        primaryChips.add(
          FilterChipSpec(
            label: TrainingFacets.tags[id]!,
            selected: _filter.impact == id,
            onTap: () => _set(
              _filter.impact == id
                  ? _filter.copyWith(clearImpact: true)
                  : _filter.copyWith(impact: id),
            ),
          ),
        );
      }
    }
    final extra =
        _filter.equipment.length +
        (_filter.location == null ? 0 : 1) +
        (_filter.difficulty == null ? 0 : 1);
    final isLoading = provider.isLoading && provider.exercises.isEmpty;
    final showsEmptyState = count == 0 && provider.error == null && !isLoading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _search,
          onChanged: (v) => _set(_filter.copyWith(query: v)),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            labelText: 'Buscar por nombre',
            hintText: 'Ej.: pechadas, push-up, sentadilla',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Limpiar búsqueda',
                    onPressed: () {
                      _search.clear();
                      _set(_filter.copyWith(query: ''));
                    },
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        if (primaryChips.isNotEmpty) ...[
          FilterChipBar(chips: primaryChips),
          const SizedBox(height: 4),
        ],
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: () => _openFilters(context),
              icon: const Icon(Icons.tune),
              label: Text(
                extra == 0 ? 'Equipo y más' : 'Equipo y más ($extra)',
              ),
            ),
            if (_filter.activeCount > 0 && !showsEmptyState)
              TextButton(
                onPressed: () {
                  _search.clear();
                  _set(_filter.cleared());
                },
                child: const Text('Limpiar filtros'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (provider.error != null)
          LoadNotice(
            message: 'No se pudo cargar la biblioteca.',
            onRetry: () => provider.load(force: true),
          )
        else if (isLoading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (showsEmptyState)
          EmptyState(
            icon: Icons.search_off,
            title: 'Sin coincidencias',
            message: widget.selectionMode
                ? 'Cambia la búsqueda o los filtros. También puedes crear un ejercicio propio desde el formulario.'
                : 'Cambia la búsqueda o los filtros.',
            actionLabel: _filter.isRestricted ? 'Limpiar filtros' : null,
            onAction: _filter.isRestricted
                ? () {
                    _search.clear();
                    _set(_filter.cleared().copyWith(query: ''));
                  }
                : null,
          )
        else
          Semantics(
            liveRegion: true,
            child: Text(
              count == 1 ? '1 ejercicio' : '$count ejercicios',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _openFilters(BuildContext context) async {
    final result = await showModalBottomSheet<ExerciseFilter>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _FilterSheet(initial: _filter),
    );
    if (result != null && mounted) _set(result);
  }
}

/// Fila de ejercicio en listados (sin miniaturas: legible y ligera).
class ExerciseRow extends StatelessWidget {
  const ExerciseRow({
    super.key,
    required this.exercise,
    required this.onTap,
    this.selectionMode = false,
    this.selected = false,
    this.inRoutine = false,
    this.onToggle,
  });

  final CatalogExercise exercise;
  final VoidCallback onTap;
  final bool selectionMode;
  final bool selected;
  final bool inRoutine;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final e = exercise;
    final meta = <String>[
      e.equipment
          .where((x) => x != 'mat' || e.equipment.length == 1)
          .map((x) => TrainingFacets.label(TrainingFacets.equipment, x))
          .join(', '),
      if (e.primaryMuscles.isNotEmpty)
        e.primaryMuscles
            .map((x) => TrainingFacets.label(TrainingFacets.muscles, x))
            .join(', ')
      else if (e.bodyRegions.isNotEmpty)
        e.bodyRegions
            .map((x) => TrainingFacets.label(TrainingFacets.bodyRegions, x))
            .join(', '),
      if (inRoutine) 'Ya está en la rutina',
    ];
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.only(left: 4),
          title: Text(e.name, style: theme.textTheme.titleMedium),
          subtitle: Text(meta.join(' · ')),
          trailing: selectionMode
              ? IconButton(
                  tooltip: selected
                      ? 'Quitar ${e.name} de la selección'
                      : 'Seleccionar ${e.name}',
                  isSelected: selected,
                  onPressed: onToggle,
                  icon: const Icon(Icons.add_circle_outline),
                  selectedIcon: Icon(
                    Icons.check_circle,
                    color: theme.colorScheme.primary,
                  ),
                )
              : e.media != null
              ? Tooltip(
                  message: 'Tiene demostración animada',
                  child: Icon(
                    Icons.play_circle_outline,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              : null,
        ),
        const Divider(height: 1),
      ],
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial});

  final ExerciseFilter initial;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late ExerciseFilter _f = widget.initial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget title(String t) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(t, style: theme.textTheme.titleMedium),
    );
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        Text('Filtros', style: theme.textTheme.titleLarge),
        title('Equipo'),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final e in TrainingFacets.equipmentFilters.entries)
              FilterChip(
                label: Text(e.value),
                selected: _f.equipment.contains(e.key),
                onSelected: (on) => setState(() {
                  final next = {..._f.equipment};
                  on ? next.add(e.key) : next.remove(e.key);
                  _f = _f.copyWith(equipment: next);
                }),
              ),
          ],
        ),
        title('Dónde'),
        Wrap(
          spacing: 8,
          children: [
            for (final l in TrainingFacets.locations.entries)
              ChoiceChip(
                label: Text(l.value),
                selected: _f.location == l.key,
                onSelected: (on) => setState(
                  () => _f = on
                      ? _f.copyWith(location: l.key)
                      : _f.copyWith(clearLocation: true),
                ),
              ),
          ],
        ),
        title('Dificultad'),
        Wrap(
          spacing: 8,
          children: [
            for (final d in TrainingFacets.difficulties.entries)
              ChoiceChip(
                label: Text(d.value),
                selected: _f.difficulty == d.key,
                onSelected: (on) => setState(
                  () => _f = on
                      ? _f.copyWith(difficulty: d.key)
                      : _f.copyWith(clearDifficulty: true),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        AdaptivePair(
          first: OutlinedButton(
            onPressed: () => setState(
              () => _f = _f.copyWith(
                equipment: const {},
                clearLocation: true,
                clearDifficulty: true,
              ),
            ),
            child: const Text('Quitar estos filtros'),
          ),
          second: FilledButton(
            onPressed: () => Navigator.of(context).pop(_f),
            child: const Text('Aplicar'),
          ),
        ),
      ],
    );
  }
}
