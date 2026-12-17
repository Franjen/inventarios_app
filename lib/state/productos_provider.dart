import '../data/models/models.dart';
import '../data/repositories/repositories.dart';
import 'carga_notifier.dart';

/// Administra el estado y las operaciones de productos.
class ProductosProvider extends CargaNotifier {
  ProductosProvider(this._repository);

  final ProductosRepository _repository;

  List<Producto> _productos = [];

  List<Producto> get productos => List<Producto>.unmodifiable(_productos);

  Future<bool> cargar() {
    return ejecutar(() async {
      _productos = await _repository.listar();
    });
  }

  Producto? buscarPorId(String id) {
    for (final producto in _productos) {
      if (producto.id == id) return producto;
    }

    return null;
  }

  Future<bool> crear(Producto producto) {
    return ejecutar(() async {
      final nuevo = await _repository.crear(producto);

      _productos = [..._productos, nuevo];
    });
  }

  Future<bool> actualizar(Producto producto) {
    return ejecutar(() async {
      final actualizado = await _repository.actualizar(producto);

      _reemplazar(actualizado);
    });
  }

  Future<bool> eliminar(String id) {
    return ejecutar(() async {
      await _repository.eliminar(id);

      _productos = _productos.where((item) => item.id != id).toList();
    });
  }

  /// Sincroniza el stock después de registrar un movimiento.
  void aplicarMovimiento(Movimiento movimiento) {
    final producto = buscarPorId(movimiento.productoId);

    if (producto == null) return;

    final actualizado = producto.copyWith(
      stock: producto.stock + movimiento.variacionStock,
    );

    _reemplazar(actualizado);
    notifyListeners();
  }

  void _reemplazar(Producto producto) {
    _productos = [
      for (final item in _productos)
        if (item.id == producto.id) producto else item,
    ];
  }
}
