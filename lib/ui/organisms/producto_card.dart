import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/producto.dart';
import '../atoms/status_badge.dart';

class ProductoCard extends StatelessWidget {
  const ProductoCard({
    super.key,
    required this.producto,
    required this.categoria,
    required this.onTap,
  });

  final Producto producto;
  final String categoria;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;

    final borderRadius = BorderRadius.circular(Radii.md);

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.inventory_2,
                      size: 24,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: Spacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(producto.nombre, style: text.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          '${producto.codigo} · $categoria',
                          style: text.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: Spacing.md),
                  StatusBadge.producto(producto.estado),
                ],
              ),
              const SizedBox(height: Spacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Stock: ${producto.stock} uds',
                    style: text.labelLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '\$ ${producto.precio.toStringAsFixed(2)}',
                    style: text.titleMedium?.copyWith(color: colors.primary),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
