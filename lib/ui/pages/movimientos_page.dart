import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/theme.dart';
import '../../data/models/models.dart';
import '../../state/state.dart';
import '../molecules/molecules.dart';
import '../organisms/organisms.dart';
import '../templates/templates.dart';

/// Historial de entradas y salidas del inventario tecnológico.
class MovimientosPage extends StatefulWidget {
  const MovimientosPage({super.key, required this.onCrear});

  final VoidCallback onCrear;

  @override
  State<MovimientosPage> createState() => _MovimientosPageState();
}

class _MovimientosPageState extends State<MovimientosPage> {
  String _filtro = 'Todos';
  String? _productoId;

  /// Permite filtrar el historial por producto.
  Future<void> _seleccionarProducto() async {
    final productos = context.read<ProductosProvider>().productos;

    final seleccionado = await showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(Spacing.lg),
            children: [
              Text(
                'Filtrar por producto',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              ListTile(
                title: const Text('Todos los productos'),
                onTap: () => Navigator.pop(context, ''),
              ),
              ...productos.map(
                (producto) => ListTile(
                  title: Text(producto.nombre),
                  subtitle: Text(producto.codigo),
                  onTap: () => Navigator.pop(context, producto.id),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (!mounted || seleccionado == null) return;

    setState(() {
      _productoId = seleccionado.isEmpty ? null : seleccionado;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Escucha los cambios de los proveedores.
    final movimientosProvider = context.watch<MovimientosProvider>();
    final productosProvider = context.watch<ProductosProvider>();

    // Relaciona cada producto con su nombre mediante su identificador.
    final nombresProductos = {
      for (final producto in productosProvider.productos)
        producto.id: producto.nombre,
    };

    // Filtra los movimientos sin modificar los datos originales.
    final movimientos = movimientosProvider.movimientos.where((movimiento) {
      final coincideTipo = switch (_filtro) {
        'Entradas' => movimiento.tipo == TipoMovimiento.entrada,
        'Salidas' => movimiento.tipo == TipoMovimiento.salida,
        _ => true,
      };

      final coincideProducto =
          _productoId == null || movimiento.productoId == _productoId;

      return coincideTipo && coincideProducto;
    }).toList();

    // Ordena del movimiento más reciente al más antiguo.
    movimientos.sort((a, b) => b.fecha.compareTo(a.fecha));

    return ListaTemplate(
      titulo: 'Movimientos',

      // Controla la carga y los errores de productos.
      contenido: CargaView(
        notifier: productosProvider,
        onReintentar: () => productosProvider.cargar(),

        // Controla la carga y los errores de movimientos.
        child: CargaView(
          notifier: movimientosProvider,
          onReintentar: () => movimientosProvider.cargar(),

          child: Padding(
            padding: const EdgeInsets.only(top: Spacing.lg),
            child: Column(
              children: [
                // Filtros por tipo de movimiento y producto.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChipsRow(
                          options: const ['Todos', 'Entradas', 'Salidas'],
                          selected: _filtro,
                          onSelected: (valor) {
                            setState(() {
                              _filtro = valor;

                              if (valor == 'Todos') {
                                _productoId = null;
                              }
                            });
                          },
                        ),

                        FilterChip(
                          label: const Text('Producto'),
                          selected: _productoId != null,
                          avatar: const Icon(Icons.arrow_drop_down, size: 18),
                          onSelected: (_) => _seleccionarProducto(),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: Spacing.md),

                // Muestra el historial o el estado vacío.
                Expanded(
                  child: movimientos.isEmpty
                      ? EstadoView(
                          tipo: EstadoViewTipo.vacio,
                          titulo: 'Sin movimientos',
                          mensaje: 'No existen movimientos para los filtros seleccionados.',
                          accionLabel: 'Limpiar filtros',
                          onAccion: () {
                            setState(() {
                              _filtro = 'Todos';
                              _productoId = null;
                            });
                          },
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            Spacing.lg,
                            0,
                            Spacing.lg,
                            88,
                          ),
                          itemCount: movimientos.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: Spacing.md),
                          itemBuilder: (context, index) {
                            final movimiento = movimientos[index];

                            // Obtiene el nombre del producto asociado.
                            final nombreProducto =
                                nombresProductos[movimiento.productoId] ??
                                'Producto no disponible';

                            return MovimientoCard(
                              movimiento: movimiento,
                              nombreProducto: nombreProducto,
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),

      // Ambos roles pueden registrar movimientos.
      // El botón aparece cuando ambas cargas son exitosas.
      botonFlotante: movimientosProvider.exitoso && productosProvider.exitoso
          ? AppFab(tooltip: 'Nuevo movimiento', onPressed: widget.onCrear)
          : null,
    );
  }
}
