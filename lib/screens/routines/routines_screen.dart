import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/routine.dart';
import '../../providers/routine_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/fit_life_layout.dart';
import 'filter_chip_bar.dart';
import 'library/explore_view.dart';
import 'routine_detail_screen.dart';
import 'routine_form_screen.dart';

/// Biblioteca personal y filtros conservados al cambiar de destino.
class RoutinesScreen extends StatefulWidget {
  const RoutinesScreen({super.key});

  @override
  State<RoutinesScreen> createState() => _RoutinesScreenState();
}

class _RoutinesScreenState extends State<RoutinesScreen> {
  final _search = TextEditingController();
  String? _category;
  bool _onlyFavorites = false;
  bool _explore = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openForm() => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const RoutineFormScreen()));

  void _openDetail(Routine routine) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => RoutineDetailScreen(routine: routine),
    ),
  );

  void _clearFilters() => setState(() {
    _search.clear();
    _category = null;
    _onlyFavorites = false;
  });

  List<Routine> _filter(List<Routine> routines) {
    final query = _search.text.trim().toLowerCase();
    return routines
        .where(
          (routine) =>
              (_category == null || routine.category == _category) &&
              (!_onlyFavorites || routine.isFavorite) &&
              (query.isEmpty ||
                  routine.name.toLowerCase().contains(query) ||
                  routine.description.toLowerCase().contains(query)),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RoutineProvider>();
    final all = provider.routines;
    final filtered = _filter(all);
    return Scaffold(
      appBar: AppBar(title: const Text('Entrenar')),
      body: PageWidth(
        child: ListView.builder(
          key: const PageStorageKey('routine-library'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          itemCount: _explore ? 2 : filtered.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) return _controls(provider, filtered);
            if (_explore) return const ExploreView();
            final routine = filtered[index - 1];
            return _RoutineRow(
              routine: routine,
              onTap: () => _openDetail(routine),
              onToggleFavorite: routine.id == null
                  ? null
                  : () => provider.toggleFavorite(routine.id!),
            );
          },
        ),
      ),
    );
  }

  Widget _controls(RoutineProvider provider, List<Routine> filtered) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: AppColors.of(context).training.surface,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text('Rutinas', style: theme.textTheme.titleLarge),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _openForm,
                  icon: const Icon(Icons.add),
                  label: const Text('Nueva rutina'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(
              value: false,
              label: Text('Mis rutinas'),
              icon: Icon(Icons.list_alt),
            ),
            ButtonSegment(
              value: true,
              label: Text('Explorar'),
              icon: Icon(Icons.travel_explore),
            ),
          ],
          selected: {_explore},
          onSelectionChanged: (v) => setState(() => _explore = v.first),
        ),
        const SizedBox(height: 16),
        if (!_explore) ..._listControls(provider, filtered),
      ],
    );
  }

  List<Widget> _listControls(
    RoutineProvider provider,
    List<Routine> filtered,
  ) => [
    TextField(
      controller: _search,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: 'Buscar rutinas',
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
    const SizedBox(height: 8),
    FilterChipBar(
      chips: [
        FilterChipSpec(
          label: 'Todas',
          selected: _category == null && !_onlyFavorites,
          onTap: _clearFilters,
        ),
        FilterChipSpec(
          label: 'Favoritas',
          icon: Icons.star_outline,
          selected: _onlyFavorites,
          onTap: () => setState(() => _onlyFavorites = !_onlyFavorites),
        ),
        for (final category in RoutineCategory.all)
          FilterChipSpec(
            label: category,
            selected: _category == category,
            onTap: () => setState(
              () => _category = _category == category ? null : category,
            ),
          ),
      ],
    ),
    const SizedBox(height: 12),
    if (provider.error != null)
      LoadNotice(
        message: 'No se pudieron actualizar las rutinas.',
        onRetry: provider.load,
      )
    else if (provider.isLoading && provider.routines.isEmpty)
      const Center(child: CircularProgressIndicator())
    else if (provider.routines.isEmpty)
      const EmptyState(
        icon: Icons.fitness_center,
        title: 'Aún no tienes rutinas',
        message: 'Aquí aparecerán tus rutinas guardadas.',
      )
    else if (filtered.isEmpty)
      EmptyState(
        icon: Icons.search_off,
        title: 'Sin resultados',
        message: 'Prueba con otra búsqueda o cambia los filtros.',
        actionLabel: 'Limpiar filtros',
        onAction: _clearFilters,
      ),
  ];
}

class _RoutineRow extends StatelessWidget {
  const _RoutineRow({
    required this.routine,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final Routine routine;
  final VoidCallback onTap;
  final VoidCallback? onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.only(left: 4),
          leading: Icon(
            CategoryStyle.icon(routine.category),
            color: theme.colorScheme.onSurfaceVariant,
          ),
          title: Text(routine.name, style: theme.textTheme.titleMedium),
          subtitle: Text(
            '${routine.durationMinutes} min · ${Fmt.plural(routine.exercises.length, 'ejercicio', 'ejercicios')}',
          ),
          trailing: IconButton(
            tooltip: routine.isFavorite
                ? 'Quitar de favoritas'
                : 'Marcar favorita',
            isSelected: routine.isFavorite,
            onPressed: onToggleFavorite,
            icon: const Icon(Icons.star_outline),
            selectedIcon: Icon(Icons.star, color: theme.colorScheme.primary),
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}
