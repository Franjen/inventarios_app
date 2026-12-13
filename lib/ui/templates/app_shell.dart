import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../organisms/app_navigation_bar.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _seleccionar(int indice) {
    navigationShell.goBranch(
      indice,
      initialLocation: indice == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppNavigationBar(
        indiceSeleccionado: navigationShell.currentIndex,
        onSeleccionado: _seleccionar,
      ),
    );
  }
}
