import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/theme.dart';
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
  Timer? _temporizadorBusqueda;
  String _estado = 'Todos';

  @override
  void initState() {
    super.initState();
    _buscador.text = context.read<ProductosProvider>().busqueda;
  }

  /// Los chips mantienen la apariencia del prototipo; la API recibe el ID.
  List<String> _categorias(CategoriasProvider provider) => [
    'Todos',
    ...provider.categorias.map((item) => item.nombre),
  ];

  /// El backend filtra por categoría, SKU, nombre y marca.
  /// La selección del estado de stock se aplica a la página actual.
  List<Producto> _productosFiltrados(ProductosProvider provider) {
    return provider.productos.where((producto) {
      return switch (_estado) {
        'Disponible' => producto.stock > producto.stockMinimo,
        'Stock bajo' =>
          producto.stock > 0 && producto.stock <= producto.stockMinimo,
        'Agotado' => producto.stock == 0,
        _ => true,
      };
    }).toList();
  }

  void _buscarConPausa(String valor) {
    _temporizadorBusqueda?.cancel();
    _temporizadorBusqueda = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      final provider = context.read<ProductosProvider>();
      unawaited(
        provider.filtrar(busqueda: valor, categoriaId: provider.categoriaId),
      );
    });
  }

  void _limpiarBusqueda() {
    // Evita que el teclado o el foco del buscador interfieran con los filtros.
    FocusManager.instance.primaryFocus?.unfocus();
    _temporizadorBusqueda?.cancel();
    _buscador.clear();
    final provider = context.read<ProductosProvider>();
    unawaited(
      provider.filtrar(busqueda: '', categoriaId: provider.categoriaId),
    );
  }

  void _limpiarFiltros() {
    FocusManager.instance.primaryFocus?.unfocus();
    _temporizadorBusqueda?.cancel();
    _buscador.clear();
    setState(() => _estado = 'Todos');
    unawaited(context.read<ProductosProvider>().filtrar(busqueda: ''));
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
                  onTap: () => Navigator.of(context).pop(estado),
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
    _temporizadorBusqueda?.cancel();
    _buscador.dispose();
    super.dispose();
  }

  /// Controles visibles únicamente cuando hay más de una página.
  Widget _paginacion(ProductosProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Página anterior',
          onPressed: provider.pagina > 1
              ? () => provider.irPagina(provider.pagina - 1)
              : null,
          icon: const Icon(Icons.chevron_left),
        ),
        Text('Página ${provider.pagina} de ${provider.totalPaginas}'),
        IconButton(
          tooltip: 'Página siguiente',
          onPressed: provider.pagina < provider.totalPaginas
              ? () => provider.irPagina(provider.pagina + 1)
              : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final productosProvider = context.watch<ProductosProvider>();
    final categoriasProvider = context.watch<CategoriasProvider>();
    final productos = _productosFiltrados(productosProvider);
    final categorias = _categorias(categoriasProvider);
    final categoriaSeleccionada = productosProvider.categoriaId == null
        ? null
        : categoriasProvider.buscarPorId(productosProvider.categoriaId!);
    final variasPaginas = productosProvider.totalPaginas > 1;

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
        onChanged: _buscarConPausa,
        onClear: _limpiarBusqueda,
      ),
      filtros: FilterChipsRow(
        options: categorias,
        selected: categoriaSeleccionada?.nombre ?? 'Todos',
        onSelected: (valor) {
          FocusManager.instance.primaryFocus?.unfocus();
          _temporizadorBusqueda?.cancel();
          String? id;
          if (valor != 'Todos') {
            for (final categoria in categoriasProvider.categorias) {
              if (categoria.nombre == valor) {
                id = categoria.id;
                break;
              }
            }
          }
          unawaited(
            productosProvider.filtrar(
              busqueda: _buscador.text,
              categoriaId: id,
            ),
          );
        },
      ),
      contenido: CargaView(
        notifier: categoriasProvider,
        onReintentar: () => categoriasProvider.cargar(),
        child: CargaView(
          notifier: productosProvider,
          conservarContenido: productosProvider.haCargado,
          onReintentar: () => productosProvider.cargar(),
          child: productos.isEmpty
              ? Column(
                  children: [
                    Expanded(
                      child: EstadoView(
                        tipo: EstadoViewTipo.vacio,
                        titulo: 'No hay productos',
                        mensaje: variasPaginas
                            ? 'No hay coincidencias en esta página. Consulta las demás páginas.'
                            : 'No se encontraron productos con los filtros seleccionados.',
                        accionLabel: 'Limpiar filtros',
                        onAccion: _limpiarFiltros,
                      ),
                    ),
                    if (variasPaginas) ...[
                      _paginacion(productosProvider),
                      const SizedBox(height: 88),
                    ],
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    Spacing.lg,
                    Spacing.xs,
                    Spacing.lg,
                    88,
                  ),
                  itemCount: productos.length + (variasPaginas ? 1 : 0),
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: Spacing.md),
                  itemBuilder: (context, index) {
                    if (index == productos.length) {
                      return _paginacion(productosProvider);
                    }
                    final producto = productos[index];
                    final categoria = categoriasProvider.buscarPorId(
                      producto.categoriaId,
                    );
                    return ProductoCard(
                      producto: producto,
                      categoria:
                          categoria?.nombre ??
                          producto.categoriaNombre ??
                          'Sin categoría',
                      onTap: () => widget.onDetalle(producto),
                    );
                  },
                ),
        ),
      ),
      botonFlotante:
          widget.usuario.esAdmin &&
              (productosProvider.exitoso ||
                  (productosProvider.haCargado &&
                      productosProvider.cargando)) &&
              categoriasProvider.exitoso
          ? AppFab(
              tooltip: 'Nuevo producto',
              onPressed: () {
                if (!productosProvider.cargando) widget.onCrear();
              },
            )
          : null,
    );
  }
}
