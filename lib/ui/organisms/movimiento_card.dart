import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../data/models/movimiento.dart';

class MovimientoCard extends StatelessWidget {
  const MovimientoCard({
    super.key,
    required this.movimiento,
    required this.nombreProducto,
  });

  final Movimiento movimiento;
  final String nombreProducto;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;

    final esEntrada = movimiento.tipo == TipoMovimiento.entrada;

    final fecha = Formatters.fecha(movimiento.fecha);
    final motivo = movimiento.motivo ?? movimiento.tipo.label;

    return Container(
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: esEntrada
                  ? colors.primaryContainer
                  : colors.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              esEntrada ? Icons.arrow_downward : Icons.arrow_upward,
              size: 24,
              color: esEntrada
                  ? colors.onPrimaryContainer
                  : colors.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: Spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nombreProducto, style: text.titleSmall),
                const SizedBox(height: 2),
                Text(
                  '$motivo · $fecha',
                  style: text.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Spacing.md),
          Text(
            Formatters.cantidadMovimiento(movimiento.variacionStock),
            style: text.titleMedium?.copyWith(
              color: esEntrada ? colors.primary : colors.tertiary,
            ),
          ),
        ],
      ),
    );
  }
}
