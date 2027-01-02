import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import '../../state/state.dart';
import 'estado_view.dart';
import 'skeleton_card.dart';

/// Representa los estados de carga, error y éxito.
class CargaView extends StatelessWidget {
  const CargaView({
    super.key,
    required this.notifier,
    required this.onReintentar,
    required this.child,
    this.conservarContenido = false,
  });

  final CargaNotifier notifier;
  final VoidCallback onReintentar;
  final Widget child;

  /// Conserva la vista cargada mientras se actualiza sin sustituirla por tarjetas.
  final bool conservarContenido;

  @override
  Widget build(BuildContext context) {
    // Muestra tarjetas provisionales durante la carga.
    if ((notifier.cargando && !conservarContenido) ||
        notifier.estado == EstadoCarga.inicial) {
      return ListView.separated(
        padding: const EdgeInsets.all(Spacing.lg),
        itemCount: 4,
        separatorBuilder: (context, index) =>
            const SizedBox(height: Spacing.md),
        itemBuilder: (context, index) => const SkeletonCard(),
      );
    }

    // Permite recuperar la información ante un error.
    if (notifier.tieneError) {
      return EstadoView(
        tipo: EstadoViewTipo.error,
        titulo: 'No se pudo cargar',
        mensaje: notifier.mensajeError ?? 'Ocurrió un error inesperado.',
        accionLabel: 'Reintentar',
        onAccion: onReintentar,
      );
    }

    // Presenta el contenido cuando finaliza la carga.
    if (!conservarContenido) return child;

    // Mantiene la estructura de la lista y bloquea acciones sobre datos anteriores.
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(ignoring: notifier.cargando, child: child),
        if (notifier.cargando)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(minHeight: 2),
          ),
      ],
    );
  }
}
