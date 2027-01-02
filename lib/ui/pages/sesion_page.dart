import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/theme.dart';
import '../../state/state.dart';
import '../atoms/atoms.dart';

/// Estado transitorio de validación, restauración y borrado de sesión.
class SesionPage extends StatelessWidget {
  const SesionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sesion = context.watch<SesionProvider>();
    final errorRestauracion = sesion.estado == EstadoSesion.errorRestauracion;
    final errorCierre = sesion.estado == EstadoSesion.errorCierre;
    final tieneError = errorRestauracion || errorCierre;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(Spacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!tieneError) ...[
                    const Center(child: CircularProgressIndicator()),
                    const SizedBox(height: Spacing.lg),
                    Text(
                      sesion.estado == EstadoSesion.cerrando
                          ? 'Cerrando sesión…'
                          : 'Verificando sesión…',
                      textAlign: TextAlign.center,
                    ),
                  ] else ...[
                    Text(
                      sesion.mensaje ?? 'No se pudo verificar la sesión.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: Spacing.lg),
                    AppButton(
                      label: errorCierre ? 'Reintentar cierre' : 'Reintentar',
                      onPressed: errorCierre
                          ? () => sesion.cerrar()
                          : () => sesion.restaurar(),
                    ),
                    if (errorRestauracion) ...[
                      const SizedBox(height: Spacing.sm),
                      AppButton(
                        label: 'Volver al acceso',
                        style: AppButtonStyle.text,
                        onPressed: () => sesion.cerrar(),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
