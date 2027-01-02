import '../../core/errors/app_exception.dart';
import '../mock/inventario_store.dart';
import '../models/models.dart';
import 'simulated_network.dart';
import 'productos_repository.dart';

/// Gestiona las operaciones simuladas de productos.
class ProductosMockRepository implements ProductosRepository {
  ProductosMockRepository(this._store, this._network);

  final InventarioStore _store;
  final SimulatedNetwork _network;

  /// Consulta todos los productos.
  @override
  Future<List<Producto>> listar() {
    return _network.ejecutar(
      () => List<Producto>.unmodifiable(_store.productos),
    );
  }

  /// Reproduce la paginación y búsqueda de la API en las pruebas.
  @override
  Future<PaginaProductos> listarPagina({
    int pagina = 1,
    int limite = 10,
    String? busqueda,
    String? categoriaId,
  }) {
    return _network.ejecutar(() {
      if (pagina < 1 || limite < 1 || limite > 100) {
        throw const AppException('Paginación inválida.', codigo: 400);
      }
      final consulta = (busqueda ?? '').trim().toLowerCase();
      final filtrados = _store.productos.where((producto) {
        return (categoriaId == null || producto.categoriaId == categoriaId) &&
            (producto.nombre.toLowerCase().contains(consulta) ||
                producto.codigo.toLowerCase().contains(consulta) ||
                (producto.marca ?? '').toLowerCase().contains(consulta));
      }).toList();
      return PaginaProductos(
        productos: filtrados.skip((pagina - 1) * limite).take(limite).toList(),
        total: filtrados.length,
        pagina: pagina,
        limite: limite,
        totalPaginas: (filtrados.length / limite).ceil(),
      );
    });
  }

  /// Consulta un producto por su identificador.
  @override
  Future<Producto> obtener(String id) {
    return _network.ejecutar(() => _store.productos[_buscarIndice(id)]);
  }

  /// Crea un producto con stock inicial de cero.
  @override
  Future<Producto> crear(Producto producto) {
    return _network.ejecutar(() {
      _validar(producto);

      final nuevo = producto.copyWith(
        id: _store.generarId('p'),
        codigo: producto.codigo.trim().toUpperCase(),
        nombre: producto.nombre.trim(),
        stock: 0,
      );

      _store.productos.add(nuevo);

      return nuevo;
    });
  }

  /// Actualiza los datos sin modificar el stock existente.
  @override
  Future<Producto> actualizar(Producto producto) {
    return _network.ejecutar(() {
      final indice = _buscarIndice(producto.id);

      _validar(producto, excluirId: producto.id);

      final actualizado = producto.copyWith(
        codigo: producto.codigo.trim().toUpperCase(),
        nombre: producto.nombre.trim(),
        stock: _store.productos[indice].stock,
      );

      _store.productos[indice] = actualizado;

      return actualizado;
    });
  }

  /// Elimina un producto sin movimientos asociados.
  @override
  Future<void> eliminar(String id) {
    return _network.ejecutar<void>(() {
      final indice = _buscarIndice(id);

      final tieneMovimientos = _store.movimientos.any(
        (movimiento) => movimiento.productoId == id,
      );

      if (tieneMovimientos) {
        throw const AppException(
          'No se puede eliminar un producto con movimientos registrados.',
          codigo: 409,
        );
      }

      _store.productos.removeAt(indice);
    });
  }

  int _buscarIndice(String id) {
    final indice = _store.productos.indexWhere((producto) => producto.id == id);

    if (indice == -1) {
      throw const AppException('Producto no encontrado.', codigo: 404);
    }

    return indice;
  }

  /// Valida los datos y las relaciones del producto.
  void _validar(Producto producto, {String? excluirId}) {
    if (producto.codigo.trim().isEmpty || producto.nombre.trim().isEmpty) {
      throw const AppException(
        'El código y el nombre son obligatorios.',
        codigo: 400,
      );
    }

    if (!producto.precio.isFinite || producto.precio <= 0) {
      throw const AppException(
        'El precio debe ser mayor que cero.',
        codigo: 400,
      );
    }

    if (producto.stockMinimo < 0) {
      throw const AppException(
        'El stock mínimo no puede ser negativo.',
        codigo: 400,
      );
    }

    final categoriaExiste = _store.categorias.any(
      (categoria) => categoria.id == producto.categoriaId,
    );

    if (!categoriaExiste) {
      throw const AppException(
        'La categoría seleccionada no existe.',
        codigo: 404,
      );
    }

    final codigoDuplicado = _store.productos.any(
      (item) =>
          item.id != excluirId &&
          item.codigo.trim().toUpperCase() ==
              producto.codigo.trim().toUpperCase(),
    );

    if (codigoDuplicado) {
      throw const AppException(
        'Ya existe un producto con ese código.',
        codigo: 409,
      );
    }
  }
}
