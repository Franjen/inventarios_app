import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/models.dart';
import '../molecules/molecules.dart';

import '../organisms/organisms.dart';

import '../templates/templates.dart';

/// Historial de entradas y salidas del inventario.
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
              ...MockData.productos.map(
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
    // Filtra los movimientos sin modificar los datos.
    final movimientos = MockData.movimientos.where((movimiento) {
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

      contenido: Padding(
        padding: const EdgeInsets.only(top: Spacing.lg),
        child: Column(
          children: [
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

                        final producto = MockData.productoPorId(
                          movimiento.productoId,
                        );

                        return MovimientoCard(
                          movimiento: movimiento,
                          nombreProducto: producto.nombre,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      // Ambos roles pueden registrar movimientos.
      botonFlotante: AppFab(
        tooltip: 'Nuevo movimiento',
        onPressed: widget.onCrear,
      ),
    );
  }
}
