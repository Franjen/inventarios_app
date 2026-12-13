import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    required this.titulo,
    this.mostrarRegresar = false,
    this.onRegresar,
    this.acciones = const [],
  });

  final String titulo;
  final bool mostrarRegresar;
  final VoidCallback? onRegresar;
  final List<Widget> acciones;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppBar(
      toolbarHeight: 64,
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      automaticallyImplyLeading: false,
      titleSpacing: mostrarRegresar ? 0 : Spacing.lg,
      leading: mostrarRegresar
          ? IconButton(
              tooltip: 'Regresar',
              icon: const Icon(Icons.arrow_back),
              onPressed:
                  onRegresar ??
                  () {
                    Navigator.of(context).maybePop();
                  },
            )
          : null,
      title: Text(titulo, style: theme.textTheme.titleLarge),
      actions: acciones,
    );
  }
}
