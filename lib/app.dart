import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/router/app_router.dart';
import 'core/theme/theme.dart';
import 'state/state.dart';

/// Aplicación principal del inventario tecnológico.
class InventariosApp extends StatelessWidget {
  const InventariosApp({super.key});

  @override
  Widget build(BuildContext context) =>
      const AppProviders(child: _AppConRouter());
}

/// El router conserva sus claves durante los cambios de sesión.
class _AppConRouter extends StatefulWidget {
  const _AppConRouter();

  @override
  State<_AppConRouter> createState() => _AppConRouterState();
}

class _AppConRouterState extends State<_AppConRouter> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = AppRouter.crear(context.read<SesionProvider>());
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Inventario Tecnológico',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: ThemeMode.system,
    routerConfig: _router,
  );
}
