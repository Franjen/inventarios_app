import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../atoms/app_button.dart';

enum EstadoViewTipo { vacio, error }

class EstadoView extends StatelessWidget {
  const EstadoView({
    super.key,
    required this.tipo,
    required this.titulo,
    required this.mensaje,
    this.accionLabel,
    this.onAccion,
    this.icono,
  });

  final EstadoViewTipo tipo;
  final String titulo;
  final String mensaje;
  final String? accionLabel;
  final VoidCallback? onAccion;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;

    final esError = tipo == EstadoViewTipo.error;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icono ?? (esError ? Icons.error : Icons.inventory_2),
              size: 64,
              color: esError ? colors.error : colors.outline,
            ),
            const SizedBox(height: Spacing.md),
            Text(titulo, textAlign: TextAlign.center, style: text.titleLarge),
            const SizedBox(height: Spacing.md),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            if (accionLabel != null && onAccion != null) ...[
              const SizedBox(height: Spacing.md),
              AppButton(
                label: accionLabel!,
                onPressed: onAccion,
                icon: esError ? Icons.close : Icons.add,
                style: esError ? AppButtonStyle.filled : AppButtonStyle.tonal,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
