import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import '../atoms/atoms.dart';

class FilterChipsRow extends StatelessWidget {
  const FilterChipsRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    // Flutter Web no incluye el mouse en el arrastre de forma predeterminada.
    // Se conservan los gestos táctiles y se habilita el arrastre en Chrome.
    final comportamiento = ScrollConfiguration.of(context);
    return ScrollConfiguration(
      behavior: comportamiento.copyWith(
        dragDevices: {
          ...comportamiento.dragDevices,
          ui.PointerDeviceKind.mouse,
        },
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final option in options)
              Padding(
                padding: const EdgeInsets.only(right: Spacing.sm),
                child: AppFilterChip(
                  label: option,
                  selected: option == selected,
                  onSelected: (_) => onSelected(option),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
