import 'package:material_ui/material_ui.dart';

/// Descripción de un chip de [FilterChipBar].
class FilterChipSpec {
  /// Crea la descripción de un chip.
  const FilterChipSpec({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
}

/// Filtros desplazables que pasan a varias líneas con texto ampliado.
class FilterChipBar extends StatelessWidget {
  /// Crea la barra de chips.
  const FilterChipBar({super.key, required this.chips});

  final List<FilterChipSpec> chips;

  @override
  Widget build(BuildContext context) {
    final filters = [
      for (final chip in chips)
        FilterChip(
          label: Text(chip.label),
          avatar: chip.icon == null ? null : Icon(chip.icon, size: 18),
          selected: chip.selected,
          onSelected: (_) => chip.onTap(),
        ),
    ];
    if (MediaQuery.textScalerOf(context).scale(14) > 19) {
      return Wrap(spacing: 8, runSpacing: 4, children: filters);
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(spacing: 8, children: filters),
    );
  }
}
