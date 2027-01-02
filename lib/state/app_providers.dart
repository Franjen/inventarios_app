import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../core/network/network.dart';
import '../data/mock/inventario_store.dart';
import '../data/repositories/repositories.dart';
import 'categorias_provider.dart';
import 'productos_provider.dart';
import 'movimientos_provider.dart';

/// Configuración centralizada de la inyección de dependencias.
class AppProviders extends StatelessWidget {
  const AppProviders({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<InventarioStore>(create: (_) => InventarioStore()),

        Provider<SimulatedNetwork>(create: (_) => SimulatedNetwork()),

        // Un solo cliente Dio para todos los repositorios reales.
        if (ApiConfig.modoReal)
          Provider<Dio>(
            create: (_) => ApiClient.crear(
              urlBase: ApiConfig.urlBase,
              obtenerToken: () => ApiConfig.tokenTemporal,
            ),
            dispose: (_, cliente) => cliente.close(force: true),
          ),

        // Selecciona la fuente de datos sin modificar el provider.
        if (ApiConfig.modoReal)
          Provider<SesionTemporalRepository>(
            create: (context) => SesionTemporalRepository(context.read<Dio>()),
          ),

        Provider<CategoriasRepository>(
          create: (context) => ApiConfig.modoReal
              ? CategoriasApiRepository(context.read<Dio>())
              : CategoriasMockRepository(
                  context.read<InventarioStore>(),
                  context.read<SimulatedNetwork>(),
                ),
        ),

        // Usa el mismo cliente HTTP que Categorías, sin duplicar Dio.
        Provider<ProductosRepository>(
          create: (context) => ApiConfig.modoReal
              ? ProductosApiRepository(context.read<Dio>())
              : ProductosMockRepository(
                  context.read<InventarioStore>(),
                  context.read<SimulatedNetwork>(),
                ),
        ),

        Provider<MovimientosRepository>(
          create: (context) => MovimientosRepository(
            context.read<InventarioStore>(),
            context.read<SimulatedNetwork>(),
          ),
        ),

        ChangeNotifierProvider<CategoriasProvider>(
          create: (context) =>
              CategoriasProvider(context.read<CategoriasRepository>())
                ..cargar(),
        ),

        ChangeNotifierProvider<ProductosProvider>(
          create: (context) =>
              ProductosProvider(context.read<ProductosRepository>())..cargar(),
        ),

        ChangeNotifierProvider<MovimientosProvider>(
          create: (context) => MovimientosProvider(
            context.read<MovimientosRepository>(),
            context.read<ProductosProvider>(),
          )..cargar(),
        ),
      ],
      child: child,
    );
  }
}
