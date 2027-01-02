import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../core/network/network.dart';
import '../core/security/security.dart';
import '../data/mock/inventario_store.dart';
import '../data/repositories/repositories.dart';
import 'state.dart';

/// Configuración única de repositorios, cliente HTTP
/// y estados de la aplicación.
class AppProviders extends StatelessWidget {
  const AppProviders({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Almacenamiento local para el modo simulado.
        Provider<InventarioStore>(create: (_) => InventarioStore()),

        // Simulación de las solicitudes de red.
        Provider<SimulatedNetwork>(create: (_) => SimulatedNetwork()),

        // Administración del token de autenticación.
        Provider<TokenSesion>(create: (_) => TokenSesion()),

        // Selecciona el almacenamiento según el modo de ejecución.
        Provider<AlmacenSesion>(
          create: (_) =>
              ApiConfig.modoReal ? AlmacenSeguro() : AlmacenSesionMemoria(),
        ),

        // Cliente HTTP disponible únicamente en modo real.
        if (ApiConfig.modoReal)
          Provider<Dio>(
            create: (context) {
              final token = context.read<TokenSesion>();

              return ApiClient.crear(
                urlBase: ApiConfig.urlBase,
                obtenerToken: () => token.valor,
                alExpirarSesion: token.notificarExpiracion,
              );
            },
            dispose: (_, cliente) => cliente.close(force: true),
          ),

        // Repositorio de autenticación mediante la API.
        if (ApiConfig.modoReal)
          Provider<AuthRepository>(
            create: (context) => AuthApiRepository(context.read<Dio>()),
          ),

        // Administra la sesión y restaura las credenciales.
        ChangeNotifierProvider<SesionProvider>(
          create: (context) {
            final sesion = SesionProvider(
              context.read<AlmacenSesion>(),
              context.read<TokenSesion>(),
              ApiConfig.modoReal ? context.read<AuthRepository>() : null,
            );

            // Restaura la sesión únicamente en modo real.
            if (ApiConfig.modoReal) {
              unawaited(sesion.restaurar());
            }

            return sesion;
          },
        ),

        // Selecciona el repositorio real o simulado de categorías.
        Provider<CategoriasRepository>(
          create: (context) => ApiConfig.modoReal
              ? CategoriasApiRepository(context.read<Dio>())
              : CategoriasMockRepository(
                  context.read<InventarioStore>(),
                  context.read<SimulatedNetwork>(),
                ),
        ),

        // Selecciona el repositorio real o simulado de productos.
        Provider<ProductosRepository>(
          create: (context) => ApiConfig.modoReal
              ? ProductosApiRepository(context.read<Dio>())
              : ProductosMockRepository(
                  context.read<InventarioStore>(),
                  context.read<SimulatedNetwork>(),
                ),
        ),

        // Repositorio simulado de movimientos del inventario.
        Provider<MovimientosRepository>(
          create: (context) => MovimientosRepository(
            context.read<InventarioStore>(),
            context.read<SimulatedNetwork>(),
          ),
        ),

        // Estado de categorías asociado a la sesión activa.
        // Descarta los datos anteriores al cambiar de identidad.
        ChangeNotifierProxyProvider<SesionProvider, CategoriasProvider>(
          create: (context) => CategoriasProvider(
            context.read<CategoriasRepository>(),
            generacionSesion: -1,
          ),
          update: (context, sesion, anterior) {
            // Conserva el estado si la sesión no ha cambiado.
            if (anterior != null &&
                anterior.generacionSesion == sesion.generacion) {
              return anterior;
            }

            final nuevo = CategoriasProvider(
              context.read<CategoriasRepository>(),
              generacionSesion: sesion.generacion,
            );

            // Consulta las categorías únicamente con sesión activa.
            if (sesion.autenticada) {
              unawaited(nuevo.cargar());
            }

            return nuevo;
          },
        ),

        // Estado de productos asociado a la sesión activa.
        ChangeNotifierProxyProvider<SesionProvider, ProductosProvider>(
          create: (context) => ProductosProvider(
            context.read<ProductosRepository>(),
            generacionSesion: -1,
          ),
          update: (context, sesion, anterior) {
            // Conserva el estado si la sesión no ha cambiado.
            if (anterior != null &&
                anterior.generacionSesion == sesion.generacion) {
              return anterior;
            }

            final nuevo = ProductosProvider(
              context.read<ProductosRepository>(),
              generacionSesion: sesion.generacion,
            );

            // Consulta los productos únicamente con sesión activa.
            if (sesion.autenticada) {
              unawaited(nuevo.cargar());
            }

            return nuevo;
          },
        ),

        // Estado de movimientos dependiente de la sesión
        // y del estado de productos.
        ChangeNotifierProxyProvider2<
          SesionProvider,
          ProductosProvider,
          MovimientosProvider
        >(
          create: (context) => MovimientosProvider(
            context.read<MovimientosRepository>(),
            context.read<ProductosProvider>(),
            generacionSesion: -1,
          ),
          update: (context, sesion, productos, anterior) {
            // Conserva el estado si la sesión no ha cambiado.
            if (anterior != null &&
                anterior.generacionSesion == sesion.generacion) {
              return anterior;
            }

            final nuevo = MovimientosProvider(
              context.read<MovimientosRepository>(),
              productos,
              generacionSesion: sesion.generacion,
            );

            // Los movimientos reales se incorporarán en la tarea 08.
            // Carga los movimientos simulados con una sesión activa.
            if (sesion.autenticada && !ApiConfig.modoReal) {
              unawaited(nuevo.cargar());
            }

            return nuevo;
          },
        ),
      ],
      child: child,
    );
  }
}
