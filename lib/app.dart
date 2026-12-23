import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/theme/theme.dart';

import 'state/state.dart';

/// Aplicación principal del inventario tecnológico.
class InventariosApp extends StatefulWidget {
  const InventariosApp({super.key});

  @override
  State<InventariosApp> createState() => _InventariosAppState();
}

class _InventariosAppState extends State<InventariosApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = AppRouter.crear();
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      child: MaterialApp.router(
        title: 'Inventario Tecnológico',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        routerConfig: _router,
      ),
    );
  }
}
