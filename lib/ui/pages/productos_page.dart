import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/producto.dart';
import '../../data/models/usuario.dart';
import '../molecules/app_fab.dart';
import '../molecules/filter_chips_row.dart';
import '../molecules/search_field.dart';
import '../organisms/estado_view.dart';
import '../organisms/producto_card.dart';
import '../templates/lista_template.dart';

/// Listado de productos para ADMIN y BODEGUERO.
class ProductosPage extends StatefulWidget {
  const ProductosPage({
    super.key,
    required this.usuario,
    required this.onDetalle,
    required this.onCrear,
  });

  final Usuario usuario;
  final ValueChanged<Producto> onDetalle;
  final VoidCallback onCrear;

  @override
  State<ProductosPage> createState() => _ProductosPageState();
}

class _ProductosPageState extends State<ProductosPage> {
  final _buscador = TextEditingController();

  String _busqueda = '';
  String _categoria = 'Todos';
  String _estado = 'Todos';

  List<String> get _categorias => [
    'Todos',
    ...MockData.categorias.map((item) => item.nombre),
  ];

  /// Aplica los filtros de búsqueda, categoría y estado.
  List<Producto> get _productosFiltrados {
    final consulta = _busqueda.trim().toLowerCase();

    return MockData.productos.where((producto) {
      final categoria = MockData.categoriaPorId(producto.categoriaId);

      final coincideBusqueda =
          producto.nombre.toLowerCase().contains(consulta) ||
          producto.codigo.toLowerCase().contains(consulta);

      final coincideCategoria =
          _categoria == 'Todos' || categoria.nombre == _categoria;

      final coincideEstado = switch (_estado) {
        'Disponible' => producto.stock > producto.stockMinimo,
        'Stock bajo' =>
          producto.stock > 0 && producto.stock <= producto.stockMinimo,
        'Agotado' => producto.stock == 0,
        _ => true,
      };

      return coincideBusqueda && coincideCategoria && coincideEstado;
    }).toList();
  }

  void _limpiarFiltros() {
    _buscador.clear();

    setState(() {
      _busqueda = '';
      _categoria = 'Todos';
      _estado = 'Todos';
    });
  }

  Future<void> _mostrarFiltros() async {
    final seleccionado = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(Spacing.lg),
                child: Text(
                  'Filtrar por estado',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              for (final estado in [
                'Todos',
                'Disponible',
                'Stock bajo',
                'Agotado',
              ])
                ListTile(
                  title: Text(estado),
                  trailing: _estado == estado ? const Icon(Icons.check) : null,
                  onTap: () {
                    Navigator.of(context).pop(estado);
                  },
                ),
            ],
          ),
        );
      },
    );

    if (!mounted || seleccionado == null) return;

    setState(() => _estado = seleccionado);
  }

  @override
  void dispose() {
    _buscador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productos = _productosFiltrados;

    return ListaTemplate(
      titulo: 'Productos',

      acciones: [
        IconButton(
          tooltip: 'Filtros',
          onPressed: _mostrarFiltros,
          icon: const Icon(Icons.filter_list),
        ),
      ],

      buscador: SearchField(
        controller: _buscador,
        hint: 'Buscar por nombre o código',
        onChanged: (valor) {
          setState(() => _busqueda = valor);
        },
        onClear: () {
          _buscador.clear();
          setState(() => _busqueda = '');
        },
      ),

      filtros: FilterChipsRow(
        options: _categorias,
        selected: _categoria,
        onSelected: (valor) {
          setState(() => _categoria = valor);
        },
      ),

      contenido: productos.isEmpty
          ? EstadoView(
              tipo: EstadoViewTipo.vacio,
              titulo: 'No hay productos',
              mensaje:
                  'No se encontraron productos con los filtros seleccionados.',
              accionLabel: 'Limpiar filtros',
              onAccion: _limpiarFiltros,
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                Spacing.lg,
                Spacing.xs,
                Spacing.lg,
                88,
              ),
              itemCount: productos.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: Spacing.md),
              itemBuilder: (context, index) {
                final producto = productos[index];

                final categoria = MockData.categoriaPorId(producto.categoriaId);

                return ProductoCard(
                  producto: producto,
                  categoria: categoria.nombre,
                  onTap: () => widget.onDetalle(producto),
                );
              },
            ),

      // Solamente ADMIN puede crear productos.
      botonFlotante: widget.usuario.esAdmin
          ? AppFab(tooltip: 'Nuevo producto', onPressed: widget.onCrear)
          : null,
    );
  }
}
