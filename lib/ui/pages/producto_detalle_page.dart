import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';

import '../../data/models/models.dart';

import '../atoms/atoms.dart';

import '../organisms/organisms.dart';

/// Pantalla de detalle reutilizable para ADMIN y BODEGUERO.
class ProductoDetallePage extends StatelessWidget {
  const ProductoDetallePage({
    super.key,
    required this.producto,
    required this.categoria,
    required this.usuario,
    required this.onRegresar,
    required this.onRegistrarMovimiento,
    this.onEditar,
    this.onEliminar,
  });

  final Producto producto;
  final String categoria;
  final Usuario usuario;

  final VoidCallback onRegresar;
  final VoidCallback onRegistrarMovimiento;
  final VoidCallback? onEditar;
  final VoidCallback? onEliminar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppTopBar(
        titulo: 'Detalle',
        mostrarRegresar: true,
        onRegresar: onRegresar,
        acciones: [
          // Acciones exclusivas del administrador.
          if (usuario.esAdmin) ...[
            IconButton(
              tooltip: 'Editar producto',
              icon: const Icon(Icons.edit),
              onPressed: onEditar,
            ),
            IconButton(
              tooltip: 'Eliminar producto',
              icon: const Icon(Icons.delete),
              onPressed: onEliminar,
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Spacing.lg),
          children: [
            // Cabecera del producto según el diseño de Figma.
            Container(
              padding: const EdgeInsets.all(Spacing.lg),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(Radii.md),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(producto.nombre, style: text.headlineSmall),
                  const SizedBox(height: Spacing.sm),
                  Text(
                    producto.codigo,
                    style: text.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Spacing.sm),
                  StatusBadge.producto(producto.estado),
                ],
              ),
            ),

            const SizedBox(height: Spacing.md),

            _DatoProducto(etiqueta: 'Categoría', valor: categoria),

            const SizedBox(height: Spacing.md),

            _DatoProducto(
              etiqueta: 'Precio',
              valor: '\$ ${producto.precio.toStringAsFixed(2)}',
            ),

            const SizedBox(height: Spacing.md),

            _DatoProducto(
              etiqueta: 'Stock actual',
              valor: '${producto.stock} uds',
            ),

            const SizedBox(height: Spacing.md),

            _DatoProducto(
              etiqueta: 'Stock mínimo',
              valor: '${producto.stockMinimo} uds',
            ),

            const SizedBox(height: Spacing.md),

            _DatoProducto(
              etiqueta: 'Descripción',
              valor: producto.descripcion?.isNotEmpty == true
                  ? producto.descripcion!
                  : 'Sin descripción',
            ),

            const SizedBox(height: Spacing.md),

            // Disponible para ambos roles.
            SizedBox(
              width: double.infinity,
              child: AppButton(
                label: 'Registrar movimiento',
                icon: Icons.swap_vert,
                onPressed: onRegistrarMovimiento,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Componente interno para presentar los datos del producto.
class _DatoProducto extends StatelessWidget {
  const _DatoProducto({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiqueta,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: Spacing.lg),
          Expanded(
            child: Text(
              valor,
              textAlign: TextAlign.end,
              style: theme.textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
