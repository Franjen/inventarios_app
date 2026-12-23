import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/mock/mock_data.dart';
import '../../data/models/models.dart';
import '../../ui/pages/pages.dart';
import '../../ui/templates/templates.dart';

/// Configuración de las rutas del inventario tecnológico.
class AppRouter {
  AppRouter._();

  static GoRouter crear() {
    Usuario? usuarioActual;

    // Navegador principal para pantallas sin barra inferior.
    final rootNavigatorKey = GlobalKey<NavigatorState>();

    return GoRouter(
      navigatorKey: rootNavigatorKey,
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
                      parentNavigatorKey: rootNavigatorKey,

                      // Solo el administrador puede crear productos.
                      redirect: (context, state) {
                        if (usuarioActual?.esAdmin != true) {
                          return '/productos';
                        }

                        return null;
                      },

                      builder: (context, state) {
                        return ProductoFormPage(
                          categorias: MockData.categorias,
                          productos: MockData.productos,

                          onCancelar: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/productos');
                            }
                          },

                          onGuardar: (producto) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Producto validado correctamente (simulación)',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),

                    GoRoute(
                      path: ':id/editar',
                      parentNavigatorKey: rootNavigatorKey,

                      // Comprueba el rol y la existencia del producto.
                      redirect: (context, state) {
                        if (usuarioActual?.esAdmin != true) {
                          return '/productos';
                        }

                        final id = state.pathParameters['id'];

                        final existe = MockData.productos.any(
                          (producto) => producto.id == id,
                        );

                        return existe ? null : '/productos';
                      },

                      builder: (context, state) {
                        final id = state.pathParameters['id']!;
                        final producto = MockData.productoPorId(id);

                        return ProductoFormPage(
                          producto: producto,
                          categorias: MockData.categorias,
                          productos: MockData.productos,

                          onCancelar: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/productos/$id');
                            }
                          },

                          onGuardar: (productoEditado) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Cambios validados correctamente (simulación)',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),

                    GoRoute(
                      path: ':id',
                      parentNavigatorKey: rootNavigatorKey,

                      // Evita acceder a productos que no existen.
                      redirect: (context, state) {
                        final id = state.pathParameters['id'];

                        final existe = MockData.productos.any(
                          (producto) => producto.id == id,
                        );

                        return existe ? null : '/productos';
                      },

                      builder: (context, state) {
                        final id = state.pathParameters['id']!;
                        final producto = MockData.productoPorId(id);
                        final categoria = MockData.categoriaPorId(
                          producto.categoriaId,
                        );

                        return ProductoDetallePage(
                          producto: producto,
                          categoria: categoria.nombre,
                          usuario: usuarioActual!,

                          onRegresar: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/productos');
                            }
                          },

                          // Acciones temporales hasta implementar los formularios.
                          onEditar: () {
                            context.push('/productos/${producto.id}/editar');
                          },

                          onEliminar: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Eliminación de producto en desarrollo',
                                ),
                              ),
                            );
                          },

                          onRegistrarMovimiento: () {
                            context.push(
                              '/movimientos/nuevo?productoId=${Uri.encodeComponent(producto.id)}',
                            );
                          },
                        );
                      },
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

                  builder: (context, state) {
                    return CategoriasPage(
                      usuario: usuarioActual!,

                      onCrear: () {
                        context.push('/categorias/nueva');
                      },

                      onEditar: (categoria) {
                        context.push('/categorias/${categoria.id}/editar');
                      },

                      onEliminar: (categoria) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Eliminar ${categoria.nombre} (simulación)',
                            ),
                          ),
                        );
                      },

                      onConsultar: (categoria) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(categoria.nombre)),
                        );
                      },
                    );
                  },

                  routes: [
                    // Creación exclusiva para ADMIN.
                    GoRoute(
                      path: 'nueva',
                      parentNavigatorKey: rootNavigatorKey,

                      redirect: (context, state) {
                        return usuarioActual?.esAdmin == true
                            ? null
                            : '/categorias';
                      },

                      builder: (context, state) {
                        return CategoriaFormPage(
                          categorias: MockData.categorias,

                          onCancelar: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/categorias');
                            }
                          },

                          onGuardar: (categoria) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Categoría validada correctamente (simulación)',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),

                    // Edición exclusiva para ADMIN.
                    GoRoute(
                      path: ':id/editar',
                      parentNavigatorKey: rootNavigatorKey,

                      redirect: (context, state) {
                        if (usuarioActual?.esAdmin != true) {
                          return '/categorias';
                        }

                        final id = state.pathParameters['id'];

                        final existe = MockData.categorias.any(
                          (categoria) => categoria.id == id,
                        );

                        return existe ? null : '/categorias';
                      },

                      builder: (context, state) {
                        final id = state.pathParameters['id']!;
                        final categoria = MockData.categoriaPorId(id);

                        return CategoriaFormPage(
                          categoria: categoria,
                          categorias: MockData.categorias,

                          onCancelar: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/categorias');
                            }
                          },

                          onGuardar: (categoriaEditada) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Cambios validados correctamente (simulación)',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),

            // MOVIMIENTOS.
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/movimientos',

                  builder: (context, state) {
                    return MovimientosPage(
                      onCrear: () {
                        context.push('/movimientos/nuevo');
                      },
                    );
                  },

                  routes: [
                    GoRoute(
                      path: 'nuevo',
                      parentNavigatorKey: rootNavigatorKey,

                      builder: (context, state) {
                        return MovimientoFormPage(
                          productos: MockData.productos,

                          productoInicialId:
                              state.uri.queryParameters['productoId'],

                          onCancelar: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/movimientos');
                            }
                          },

                          onRegistrar: (producto, tipo, cantidad, motivo) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Movimiento validado correctamente (simulación)',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),

            // PERFIL.
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/perfil',
                  builder: (context, state) {
                    return PerfilPage(
                      usuario: usuarioActual!,
                      onCerrarSesion: () {
                        // Elimina la sesión simulada de la memoria.
                        usuarioActual = null;

                        // Regresa a la pantalla de acceso.
                        context.go('/login');
                      },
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

// Explicación de la ruta de ejemplo: /productos/:id/editar
