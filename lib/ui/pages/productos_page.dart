import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';

import 'package:provider/provider.dart';

import '../../state/state.dart';
import '../../data/models/models.dart';

import '../molecules/molecules.dart';

import '../organisms/organisms.dart';

import '../templates/templates.dart';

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

  /// Categorías disponibles para los filtros.
  List<String> _categorias(CategoriasProvider provider) => [
    'Todos',
    ...provider.categorias.map((item) => item.nombre),
  ];

  /// Filtra los productos utilizando los datos del Provider.
  List<Producto> _productosFiltrados(
    ProductosProvider productosProvider,
    CategoriasProvider categoriasProvider,
  ) {
    final consulta = _busqueda.trim().toLowerCase();

    final categoriaSeleccionada =
        _categorias(categoriasProvider).contains(_categoria)
        ? _categoria
        : 'Todos';

    return productosProvider.productos.where((producto) {
      final categoria = categoriasProvider.buscarPorId(producto.categoriaId);

      final coincideBusqueda =
          producto.nombre.toLowerCase().contains(consulta) ||
          producto.codigo.toLowerCase().contains(consulta);

      final coincideCategoria =
          categoriaSeleccionada == 'Todos' ||
          categoria?.nombre == categoriaSeleccionada;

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
    final productosProvider = context.watch<ProductosProvider>();
    final categoriasProvider = context.watch<CategoriasProvider>();

    final productos = _productosFiltrados(
      productosProvider,
      categoriasProvider,
    );

    final categorias = _categorias(categoriasProvider);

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
        options: categorias,
        selected: categorias.contains(_categoria) ? _categoria : 'Todos',
        onSelected: (valor) {
          setState(() => _categoria = valor);
        },
      ),

      contenido: CargaView(
        notifier: categoriasProvider,
        onReintentar: () => categoriasProvider.cargar(),
        child: CargaView(
          notifier: productosProvider,
          onReintentar: () => productosProvider.cargar(),
          child: productos.isEmpty
              ? EstadoView(
                  tipo: EstadoViewTipo.vacio,
                  titulo: 'No hay productos',
                  mensaje: 'No se encontraron productos con los filtros seleccionados.',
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

                    final categoria = categoriasProvider.buscarPorId(
                      producto.categoriaId,
                    );

                    return ProductoCard(
                      producto: producto,
                      categoria: categoria?.nombre ?? 'Sin categoría',
                      onTap: () => widget.onDetalle(producto),
                    );
                  },
                ),
        ),
      ),
      botonFlotante:
          widget.usuario.esAdmin &&
              productosProvider.exitoso &&
              categoriasProvider.exitoso
          ? AppFab(tooltip: 'Nuevo producto', onPressed: widget.onCrear)
          : null,
    );
  }
}
