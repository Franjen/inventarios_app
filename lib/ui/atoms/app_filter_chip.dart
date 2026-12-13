import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_radii.dart';

class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      showCheckmark: true,
      checkmarkColor: cs.onSecondaryContainer,
      selectedColor: cs.secondaryContainer,
      backgroundColor: cs.surface,
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: selected ? cs.onSecondaryContainer : cs.onSurfaceVariant,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.sm),
      ),
      side: BorderSide(
        color: selected ? Colors.transparent : cs.outlineVariant,
      ),
    );
  }
}
