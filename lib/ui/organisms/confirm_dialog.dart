import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../atoms/app_button.dart';

class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.titulo,
    required this.mensaje,
    this.confirmarLabel = 'Confirmar',
    this.cancelarLabel = 'Cancelar',
    this.destructivo = false,
  });

  final String titulo;
  final String mensaje;
  final String confirmarLabel;
  final String cancelarLabel;
  final bool destructivo;

  static Future<bool> mostrar(
    BuildContext context, {
    required String titulo,
    required String mensaje,
    String confirmarLabel = 'Confirmar',
    String cancelarLabel = 'Cancelar',
    bool destructivo = false,
  }) async {
    final resultado = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        titulo: titulo,
        mensaje: mensaje,
        confirmarLabel: confirmarLabel,
        cancelarLabel: cancelarLabel,
        destructivo: destructivo,
      ),
    );

    return resultado ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;

    return Dialog(
      backgroundColor: colors.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: Spacing.xl,
        vertical: Spacing.xl,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.xl),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 312),
        child: Padding(
          padding: const EdgeInsets.all(Spacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo, style: text.headlineSmall),
              const SizedBox(height: Spacing.lg),
              Text(
                mensaje,
                style: text.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Spacing.lg),
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  spacing: Spacing.sm,
                  alignment: WrapAlignment.end,
                  children: [
                    AppButton(
                      label: cancelarLabel,
                      style: AppButtonStyle.text,
                      onPressed: () {
                        Navigator.of(context).pop(false);
                      },
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: destructivo
                            ? colors.error
                            : colors.primary,
                      ),
                      onPressed: () {
                        Navigator.of(context).pop(true);
                      },
                      child: Text(confirmarLabel),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
