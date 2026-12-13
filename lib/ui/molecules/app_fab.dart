import 'package:material_ui/material_ui.dart';

class AppFab extends StatelessWidget {
  const AppFab({
    super.key,
    required this.onPressed,
    this.tooltip = 'Crear',
    this.icono = Icons.add,
    this.etiqueta,
  });

  final VoidCallback onPressed;
  final String tooltip;
  final IconData icono;
  final String? etiqueta;

  @override
  Widget build(BuildContext context) {
    if (etiqueta != null) {
      return FloatingActionButton.extended(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icono),
        label: Text(etiqueta!),
      );
    }

    return FloatingActionButton(
      onPressed: onPressed,
      tooltip: tooltip,
      child: Icon(icono),
    );
  }
}
