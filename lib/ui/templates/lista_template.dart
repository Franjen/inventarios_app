import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../organisms/app_top_bar.dart';

class ListaTemplate extends StatelessWidget {
  const ListaTemplate({
    super.key,
    required this.titulo,
    required this.contenido,
    this.buscador,
    this.filtros,
    this.botonFlotante,
    this.acciones = const [],
  });

  final String titulo;
  final Widget contenido;
  final Widget? buscador;
  final Widget? filtros;
  final Widget? botonFlotante;
  final List<Widget> acciones;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(titulo: titulo, acciones: acciones),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (buscador != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Spacing.lg,
                  Spacing.sm,
                  Spacing.lg,
                  Spacing.sm,
                ),
                child: buscador!,
              ),
            if (filtros != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Spacing.lg,
                  Spacing.xs,
                  Spacing.lg,
                  Spacing.sm,
                ),
                child: filtros!,
              ),
            Expanded(child: contenido),
          ],
        ),
      ),
      floatingActionButton: botonFlotante,
    );
  }
}
