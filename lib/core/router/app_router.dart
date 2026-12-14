import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/usuario.dart';
import '../../ui/pages/galeria_page.dart';
import '../../ui/pages/login_page.dart';
import '../../ui/pages/registro_page.dart';
import '../../ui/pages/productos_page.dart';
import '../../ui/templates/app_shell.dart';

/// Configuración de las rutas del inventario tecnológico.
class AppRouter {
  AppRouter._();

  static GoRouter crear() {
    Usuario? usuarioActual;

    return GoRouter(
      initialLocation: '/login',

      // Protección temporal de las rutas del inventario.
      redirect: (context, state) {
        final ruta = state.uri.path;

        final requiereSesion = [
          '/productos',
          '/categorias',
          '/movimientos',
          '/perfil',
        ].any((prefijo) => ruta == prefijo || ruta.startsWith('$prefijo/'));

        if (requiereSesion && usuarioActual == null) {
          return '/login';
        }

        return null;
      },

      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => LoginPage(
            onLogin: (usuario) {
              usuarioActual = usuario;
              context.go('/productos');
            },
            onRegistro: () => context.go('/registro'),
          ),
        ),

        GoRoute(
          path: '/registro',
          builder: (context, state) => RegistroPage(
            onRegistro: (usuario) {
              usuarioActual = usuario;
              context.go('/productos');
            },
            onLogin: () => context.go('/login'),
          ),
        ),

        // Navegación principal del inventario.
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return AppShell(navigationShell: navigationShell);
          },

          branches: [
            // PRODUCTOS.
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/productos',
                  builder: (context, state) {
                    return ProductosPage(
                      usuario: usuarioActual!,

                      onDetalle: (producto) {
                        context.push('/productos/${producto.id}');
                      },

                      onCrear: () {
                        context.push('/productos/nuevo');
                      },
                    );
                  },

                  routes: [
                    GoRoute(
                      path: 'nuevo',

                      redirect: (context, state) {
                        if (usuarioActual?.esAdmin != true) {
                          return '/productos';
                        }

                        return null;
                      },

                      builder: (context, state) => const _PaginaProvisional(
                        titulo: 'Nuevo producto',
                        icono: Icons.add_box,
                      ),
                    ),

                    GoRoute(
                      path: ':id',
                      builder: (context, state) => const _PaginaProvisional(
                        titulo: 'Detalle de producto',
                        icono: Icons.inventory_2,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // CATEGORÍAS.
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/categorias',
                  builder: (context, state) => const _PaginaProvisional(
                    titulo: 'Categorías',
                    icono: Icons.category,
                  ),
                ),
              ],
            ),

            // MOVIMIENTOS.
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/movimientos',
                  builder: (context, state) => const _PaginaProvisional(
                    titulo: 'Movimientos',
                    icono: Icons.swap_vert,
                  ),
                ),
              ],
            ),

            // PERFIL.
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/perfil',
                  builder: (context, state) {
                    return Scaffold(
                      appBar: AppBar(title: const Text('Perfil')),
                      body: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.person, size: 64),
                            const SizedBox(height: 16),
                            Text(usuarioActual?.nombre ?? ''),
                            Text(usuarioActual?.email ?? ''),
                            Text(usuarioActual?.rol.name.toUpperCase() ?? ''),
                            const SizedBox(height: 24),
                            FilledButton.icon(
                              onPressed: () {
                                usuarioActual = null;
                                context.go('/login');
                              },
                              icon: const Icon(Icons.logout),
                              label: const Text('Cerrar sesión'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),

        // Galería de componentes de la tarea 02.
        GoRoute(
          path: '/galeria',
          builder: (context, state) => const GaleriaPage(),
        ),
      ],
    );
  }
}

/// Pantalla temporal para las secciones aún no implementadas.
class _PaginaProvisional extends StatelessWidget {
  const _PaginaProvisional({required this.titulo, required this.icono});

  final String titulo;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 64),
            const SizedBox(height: 16),
            Text(titulo),
            const SizedBox(height: 8),
            const Text('Pantalla en desarrollo'),
          ],
        ),
      ),
    );
  }
}
