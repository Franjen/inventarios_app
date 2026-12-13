import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/categoria.dart';
import '../../data/models/enums.dart';

class CategoriaTile extends StatelessWidget {
  const CategoriaTile({
    super.key,
    required this.categoria,
    required this.rol,
    this.onTap,
    this.onEditar,
    this.onEliminar,
  });

  final Categoria categoria;
  final RolUsuario rol;
  final VoidCallback? onTap;
  final VoidCallback? onEditar;
  final VoidCallback? onEliminar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final esAdmin = rol == RolUsuario.admin;

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(Radii.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Spacing.md),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.category,
                  size: 24,
                  color: colors.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(categoria.nombre, style: text.titleMedium),
                    if (categoria.descripcion != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        categoria.descripcion!,
                        style: text.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: Spacing.md),
              if (esAdmin) ...[
                IconButton(
                  tooltip: 'Editar categoría',
                  onPressed: onEditar,
                  icon: Icon(Icons.edit, color: colors.onSurfaceVariant),
                ),
                IconButton(
                  tooltip: 'Eliminar categoría',
                  onPressed: onEliminar,
                  icon: Icon(Icons.delete, color: colors.error),
                ),
              ] else
                Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
