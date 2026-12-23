import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../data/mock/inventario_store.dart';
import '../data/repositories/repositories.dart';
import 'categorias_provider.dart';
import 'productos_provider.dart';
import 'movimientos_provider.dart';

/// Configuración centralizada de las dependencias.
class AppProviders extends StatelessWidget {
  const AppProviders({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<InventarioStore>(create: (_) => InventarioStore()),

        Provider<SimulatedNetwork>(create: (_) => SimulatedNetwork()),

        Provider<CategoriasRepository>(
          create: (context) => CategoriasRepository(
            context.read<InventarioStore>(),
            context.read<SimulatedNetwork>(),
          ),
        ),

        Provider<ProductosRepository>(
          create: (context) => ProductosRepository(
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
