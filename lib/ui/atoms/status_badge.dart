import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/enums.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge.producto(this.estado, {super.key}) : movimiento = null;

  const StatusBadge.tipo(this.movimiento, {super.key}) : estado = null;

  final EstadoProducto? estado;
  final TipoMovimiento? movimiento;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final (label, fondo, texto, icono) = switch (estado) {
      EstadoProducto.disponible => (
        'Disponible',
        cs.primaryContainer,
        cs.onPrimaryContainer,
        null,
      ),
      EstadoProducto.stockBajo => (
        'Stock bajo',
        cs.tertiaryContainer,
        cs.onTertiaryContainer,
        null,
      ),
      EstadoProducto.agotado => (
        'Agotado',
        cs.errorContainer,
        cs.onErrorContainer,
        null,
      ),
      null =>
        movimiento == TipoMovimiento.entrada
            ? (
                'Entrada',
                cs.primaryContainer,
                cs.onPrimaryContainer,
                Icons.arrow_downward,
              )
            : (
                'Salida',
                cs.secondaryContainer,
                cs.onSecondaryContainer,
                Icons.arrow_upward,
              ),
    };

    return Container(
      constraints: const BoxConstraints(minHeight: 24),
      padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(Radii.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icono != null) ...[
            Icon(icono, size: 14, color: texto),
            const SizedBox(width: Spacing.xs),
          ],
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: texto),
          ),
        ],
      ),
    );
  }
}
