import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';

class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key});

  Widget _linea(Color color, double ancho, double alto) {
    return Container(
      width: ancho,
      height: alto,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(Radii.xs),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final colorSkeleton = colors.surfaceContainerHighest;

    return Semantics(
      label: 'Cargando información',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Spacing.lg),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(Radii.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colorSkeleton,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: Spacing.md),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _linea(colorSkeleton, 160, 14),
                      const SizedBox(height: Spacing.sm),
                      _linea(colorSkeleton, 100, 12),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.md),
            _linea(colorSkeleton, 120, 12),
          ],
        ),
      ),
    );
  }
}
