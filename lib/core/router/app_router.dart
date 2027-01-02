import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/state.dart';
import '../network/network.dart';
import '../../ui/organisms/organisms.dart';

import '../../data/models/models.dart';
import '../../ui/pages/pages.dart';
import '../../ui/templates/templates.dart';

/// Configuración de las rutas del inventario tecnológico.
class AppRouter {
  AppRouter._();

  static GoRouter crear(SesionProvider sesion) {
    // Navegador principal para pantallas sin barra inferior.
    final rootNavigatorKey = GlobalKey<NavigatorState>();

    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/login',
      refreshListenable: sesion,

      // Protege todas las rutas mientras se verifica la sesión y el rol real.
      redirect: (context, state) {
        final ruta = state.uri.path;
        final verificando = switch (sesion.estado) {
          EstadoSesion.restaurando ||
          EstadoSesion.cerrando ||
          EstadoSesion.errorRestauracion ||
          EstadoSesion.errorCierre => true,
          _ => false,
        };
        if (verificando) return ruta == '/sesion' ? null : '/sesion';
        if (ruta == '/sesion') {
          return sesion.autenticada ? '/productos' : '/login';
        }
        if (sesion.autenticada && (ruta == '/login' || ruta == '/registro')) {
          return '/productos';
        }

        final requiereSesion = [
          '/productos',
          '/categorias',
          '/movimientos',
          '/perfil',
        ].any((prefijo) => ruta == prefijo || ruta.startsWith('$prefijo/'));

        if (requiereSesion && !sesion.autenticada) {
          return '/login';
        }

        return null;
      },

      routes: [
        GoRoute(
          path: '/sesion',
          builder: (context, state) => const SesionPage(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => LoginPage(
            mensaje: sesion.mensaje,
            onLogin: (usuario) {
              // El callback simulado no puede iniciar una sesión real.
              sesion.iniciarSimulada(usuario);
            },
            onRegistro: () => context.go('/registro'),
          ),
        ),

        GoRoute(
          path: '/registro',
          builder: (context, state) => RegistroPage(
            onRegistro: (usuario) {
              sesion.iniciarSimulada(usuario);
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
                    final usuario = sesion.usuario;
                    if (usuario == null) return const SizedBox.shrink();
                    return ProductosPage(
                      usuario: usuario,

                      onDetalle: (producto) async {
                        final provider = context.read<ProductosProvider>();
                        final detalle = await provider.consultarDetalle(
                          producto.id,
                        );
                        if (!context.mounted) return;
                        if (detalle != null) {
                          context.push('/productos/${detalle.id}');
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                provider.mensajeError ??
                                    'No se pudo consultar el producto',
                              ),
                            ),
                          );
                        }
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
                        if (sesion.usuario?.esAdmin != true) {
                          return '/productos';
                        }

                        return null;
                      },

                      builder: (context, state) {
                        return ProductoFormPage(
                          categorias: context
                              .watch<CategoriasProvider>()
                              .categorias,
                          productos: context
                              .watch<ProductosProvider>()
                              .productos,

                          onCancelar: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/productos');
                            }
                          },

                          onGuardar: (producto) async {
                            // Comprueba los permisos del administrador.
                            if (sesion.usuario?.esAdmin != true) {
                              return;
                            }

                            final provider = context.read<ProductosProvider>();

                            if (provider.cargando) {
                              return;
                            }

                            // Solicita confirmación antes de guardar.
                            final confirmado = await ConfirmDialog.mostrar(
                              context,
                              titulo: '¿Guardar producto?',
                              mensaje: 'Se registrará ${producto.nombre}.',
                              confirmarLabel: 'Guardar',
                            );

                            if (!confirmado || !context.mounted) {
                              return;
                            }

                            if (sesion.usuario?.esAdmin != true ||
                                provider.cargando) {
                              return;
                            }

                            // Registra el producto mediante Provider.
                            final guardado = await provider.crear(producto);

                            if (!context.mounted) {
                              return;
                            }

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  guardado
                                      ? 'Producto guardado correctamente'
                                      : provider.mensajeError ??
                                            'No se pudo guardar el producto',
                                ),
                              ),
                            );

                            if (guardado) {
                              // Cierra únicamente el formulario abierto con push.
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go('/productos');
                              }
                            }
                          },
                        );
                      },
                    ),

                    GoRoute(
                      path: ':id/editar',
                      parentNavigatorKey: rootNavigatorKey,

                      // Comprueba el rol y la existencia del producto.
                      redirect: (context, state) {
                        if (sesion.usuario?.esAdmin != true) {
                          return '/productos';
                        }

                        return null;
                      },

                      builder: (context, state) {
                        final provider = context.watch<ProductosProvider>();
                        final categoriasProvider = context
                            .watch<CategoriasProvider>();
                        final id = state.pathParameters['id']!;
                        final producto = provider.buscarPorId(id);

                        if (producto == null) {
                          return Scaffold(
                            appBar: AppBar(
                              title: const Text('Editar producto'),
                            ),
                            body: CargaView(
                              notifier: provider,
                              onReintentar: () => provider.cargar(),
                              child: Center(
                                child: TextButton(
                                  onPressed: () => context.go('/productos'),
                                  child: const Text(
                                    'Producto no encontrado. Regresar',
                                  ),
                                ),
                              ),
                            ),
                          );
                        }

                        return ProductoFormPage(
                          producto: producto,
                          categorias: categoriasProvider.categorias,
                          productos: provider.productos,

                          onCancelar: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/productos/$id');
                            }
                          },

                          onGuardar: (productoEditado) async {
                            if (sesion.usuario?.esAdmin != true ||
                                provider.cargando) {
                              return;
                            }

                            final confirmado = await ConfirmDialog.mostrar(
                              context,
                              titulo: '¿Guardar cambios?',
                              mensaje: 'Se actualizará el producto.',
                              confirmarLabel: 'Guardar',
                            );

                            if (!confirmado || !context.mounted) {
                              return;
                            }

                            if (sesion.usuario?.esAdmin != true ||
                                provider.cargando) {
                              return;
                            }

                            final actualizado = await provider.actualizar(
                              productoEditado,
                            );

                            if (!context.mounted) {
                              return;
                            }

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  actualizado
                                      ? 'Producto actualizado correctamente'
                                      : provider.mensajeError ??
                                            'No se pudo actualizar el producto',
                                ),
                              ),
                            );

                            if (actualizado) {
                              // El detalle que abrió el formulario sigue en la pila.
                              // Conserva su navegador y muestra los datos del Provider.
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go('/productos/$id');
                              }
                            }
                          },
                        );
                      },
                    ),

                    GoRoute(
                      path: ':id',
                      parentNavigatorKey: rootNavigatorKey,

                      // Evita acceder a productos que no existen.
                      builder: (context, state) {
                        final provider = context.watch<ProductosProvider>();
                        final categoriasProvider = context
                            .watch<CategoriasProvider>();
                        final id = state.pathParameters['id']!;
                        final producto = provider.buscarPorId(id);

                        // Comprueba la existencia del producto.
                        if (producto == null) {
                          return Scaffold(
                            appBar: AppBar(title: const Text('Detalle')),
                            body: CargaView(
                              notifier: provider,
                              onReintentar: () => provider.cargar(),
                              child: Center(
                                child: TextButton(
                                  onPressed: () => context.go('/productos'),
                                  child: const Text(
                                    'Producto no encontrado. Regresar',
                                  ),
                                ),
                              ),
                            ),
                          );
                        }

                        final categoria = categoriasProvider.buscarPorId(
                          producto.categoriaId,
                        );

                        final usuario = sesion.usuario;
                        if (usuario == null) return const SizedBox.shrink();
                        return ProductoDetallePage(
                          producto: producto,
                          categoria:
                              categoria?.nombre ??
                              producto.categoriaNombre ??
                              'Sin categoría',
                          usuario: usuario,

                          onRegresar: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/productos');
                            }
                          },

                          onEditar: () {
                            if (sesion.usuario?.esAdmin == true) {
                              context.push('/productos/${producto.id}/editar');
                            }
                          },

                          onEliminar: () async {
                            if (sesion.usuario?.esAdmin != true ||
                                provider.cargando) {
                              return;
                            }

                            final confirmado = await ConfirmDialog.mostrar(
                              context,
                              titulo: '¿Eliminar producto?',
                              mensaje: 'Se eliminará ${producto.nombre}.',
                              confirmarLabel: 'Eliminar',
                              destructivo: true,
                            );

                            if (!confirmado || !context.mounted) {
                              return;
                            }

                            if (sesion.usuario?.esAdmin != true ||
                                provider.cargando) {
                              return;
                            }

                            final eliminado = await provider.eliminar(
                              producto.id,
                            );

                            if (!context.mounted) {
                              return;
                            }

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  eliminado
                                      ? 'Producto eliminado correctamente'
                                      : provider.mensajeError ??
                                            'No se pudo eliminar el producto',
                                ),
                              ),
                            );

                            if (eliminado) {
                              // Regresa al listado que permanece en la pila.
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go('/productos');
                              }
                            }
                          },

                          onRegistrarMovimiento: () {
                            // Evita navegar a movimientos hasta completar su integración con la API.
                            if (ApiConfig.modoReal) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Movimientos se habilitará en la siguiente etapa.',
                                  ),
                                ),
                              );
                              return;
                            }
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
                    final usuario = sesion.usuario;
                    if (usuario == null) return const SizedBox.shrink();
                    return CategoriasPage(
                      usuario: usuario,

                      onCrear: () {
                        context.push('/categorias/nueva');
                      },

                      onEditar: (categoria) {
                        context.push('/categorias/${categoria.id}/editar');
                      },

                      onEliminar: (categoria) async {
                        // Verifica los permisos del administrador.
                        if (sesion.usuario?.esAdmin != true) {
                          return;
                        }

                        final provider = context.read<CategoriasProvider>();

                        if (provider.cargando) {
                          return;
                        }

                        // Solicita confirmación antes de eliminar.
                        final confirmado = await ConfirmDialog.mostrar(
                          context,
                          titulo: '¿Eliminar categoría?',
                          mensaje: 'Se eliminará ${categoria.nombre}.',
                          confirmarLabel: 'Eliminar',
                          destructivo: true,
                        );

                        if (!confirmado || !context.mounted) {
                          return;
                        }

                        if (sesion.usuario?.esAdmin != true ||
                            provider.cargando) {
                          return;
                        }

                        final eliminado = await provider.eliminar(categoria.id);

                        if (!context.mounted) {
                          return;
                        }

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              eliminado
                                  ? 'Categoría eliminada correctamente'
                                  : provider.mensajeError ??
                                        'No se pudo eliminar la categoría',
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
                        return sesion.usuario?.esAdmin == true
                            ? null
                            : '/categorias';
                      },

                      builder: (context, state) {
                        return CategoriaFormPage(
                          categorias: context
                              .watch<CategoriasProvider>()
                              .categorias,

                          onCancelar: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/categorias');
                            }
                          },

                          onGuardar: (categoria) async {
                            // Verifica los permisos del administrador.
                            if (sesion.usuario?.esAdmin != true) {
                              return;
                            }

                            final provider = context.read<CategoriasProvider>();

                            if (provider.cargando) {
                              return;
                            }

                            // Solicita confirmación antes de guardar.
                            final confirmado = await ConfirmDialog.mostrar(
                              context,
                              titulo: '¿Guardar categoría?',
                              mensaje: 'Se registrará una nueva categoría.',
                              confirmarLabel: 'Guardar',
                            );

                            if (!confirmado || !context.mounted) {
                              return;
                            }

                            if (sesion.usuario?.esAdmin != true ||
                                provider.cargando) {
                              return;
                            }

                            // Registra la categoría mediante Provider.
                            final guardado = await provider.crear(categoria);

                            if (!context.mounted) {
                              return;
                            }

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  guardado
                                      ? 'Categoría guardada correctamente'
                                      : provider.mensajeError ??
                                            'No se pudo guardar la categoría',
                                ),
                              ),
                            );

                            if (guardado) {
                              context.go('/categorias');
                            }
                          },
                        );
                      },
                    ),

                    // Edición exclusiva para ADMIN.
                    GoRoute(
                      path: ':id/editar',
                      parentNavigatorKey: rootNavigatorKey,

                      redirect: (context, state) {
                        if (sesion.usuario?.esAdmin != true) {
                          return '/categorias';
                        }

                        return null;
                      },

                      builder: (context, state) {
                        final provider = context.watch<CategoriasProvider>();
                        final id = state.pathParameters['id']!;
                        final categoria = provider.buscarPorId(id);

                        // Espera la carga inicial de las categorías.
                        if (categoria == null) {
                          return Scaffold(
                            appBar: AppBar(
                              title: const Text('Editar categoría'),
                            ),
                            body: CargaView(
                              notifier: provider,
                              onReintentar: () => provider.cargar(),
                              child: Center(
                                child: TextButton(
                                  onPressed: () => context.go('/categorias'),
                                  child: const Text(
                                    'Categoría no encontrada. Regresar',
                                  ),
                                ),
                              ),
                            ),
                          );
                        }

                        return CategoriaFormPage(
                          categoria: categoria,
                          categorias: provider.categorias,

                          onCancelar: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/categorias');
                            }
                          },

                          onGuardar: (categoriaEditada) async {
                            if (sesion.usuario?.esAdmin != true ||
                                provider.cargando) {
                              return;
                            }

                            final confirmado = await ConfirmDialog.mostrar(
                              context,
                              titulo: '¿Guardar cambios?',
                              mensaje: 'Se actualizará la categoría.',
                              confirmarLabel: 'Guardar',
                            );

                            if (!confirmado || !context.mounted) {
                              return;
                            }

                            if (sesion.usuario?.esAdmin != true ||
                                provider.cargando) {
                              return;
                            }

                            final actualizado = await provider.actualizar(
                              categoriaEditada,
                            );

                            if (!context.mounted) {
                              return;
                            }

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  actualizado
                                      ? 'Categoría actualizada correctamente'
                                      : provider.mensajeError ?? 'No se pudo actualizar la categoría',
                                ),
                              ),
                            );

                            if (actualizado) {
                              context.go('/categorias');
                            }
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
                    if (ApiConfig.modoReal) {
                      return Scaffold(
                        appBar: AppBar(title: const Text('Movimientos')),
                        body: const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Text(
                              'La integración de movimientos se completará en la siguiente etapa.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      );
                    }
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

                      redirect: (_, _) =>
                          ApiConfig.modoReal ? '/movimientos' : null,
                      builder: (context, state) {
                        return MovimientoFormPage(
                          productos: context
                              .watch<ProductosProvider>()
                              .productos,

                          productoInicialId:
                              state.uri.queryParameters['productoId'],

                          onCancelar: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/movimientos');
                            }
                          },

                          onRegistrar: (producto, tipo, cantidad, motivo) async {
                            // Comprueba que exista una sesión activa.
                            if (!sesion.autenticada) {
                              return;
                            }

                            final provider = context
                                .read<MovimientosProvider>();
                            final productosProvider = context
                                .read<ProductosProvider>();

                            if (provider.cargando ||
                                productosProvider.cargando) {
                              return;
                            }

                            // Solicita confirmación del movimiento.
                            final confirmado = await ConfirmDialog.mostrar(
                              context,
                              titulo: '¿Registrar movimiento?',
                              mensaje:
                                  '${tipo.label} de $cantidad unidades de ${producto.nombre}.',
                              confirmarLabel: 'Registrar',
                            );

                            if (!confirmado || !context.mounted) {
                              return;
                            }

                            if (!sesion.autenticada ||
                                provider.cargando ||
                                productosProvider.cargando) {
                              return;
                            }

                            // Registra el movimiento y sincroniza el stock.
                            final registrado = await provider.registrar(
                              productoId: producto.id,
                              tipo: tipo,
                              cantidad: cantidad,
                              motivo: motivo,
                            );

                            if (!context.mounted) {
                              return;
                            }

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  registrado
                                      ? 'Movimiento registrado correctamente'
                                      : provider.mensajeError ?? 'No se pudo registrar el movimiento',
                                ),
                              ),
                            );

                            if (registrado) {
                              context.go('/movimientos');
                            }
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
                    final usuario = sesion.usuario;
                    if (usuario == null) return const SizedBox.shrink();
                    return PerfilPage(
                      usuario: usuario,
                      onCerrarSesion: () {
                        // El proveedor borra el token y el router protege las rutas.
                        sesion.cerrar();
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
