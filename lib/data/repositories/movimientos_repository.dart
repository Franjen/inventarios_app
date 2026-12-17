import '../../core/errors/app_exception.dart';
import '../mock/inventario_store.dart';
import '../models/models.dart';
import 'simulated_network.dart';

/// Gestiona las entradas y salidas del inventario.
class MovimientosRepository {
  MovimientosRepository(this._store, this._network);

  final InventarioStore _store;
  final SimulatedNetwork _network;

  /// Consulta el historial ordenado por fecha.
  Future<List<Movimiento>> listar() {
    return _network.ejecutar(() {
      final movimientos = List<Movimiento>.of(_store.movimientos);

      movimientos.sort((a, b) => b.fecha.compareTo(a.fecha));

      return List<Movimiento>.unmodifiable(movimientos);
    });
  }

  /// Registra un movimiento y actualiza el stock.
  Future<({Movimiento movimiento, Producto producto})> registrar({
    required String productoId,
    required TipoMovimiento tipo,
    required int cantidad,
    String? motivo,
  }) {
    return _network.ejecutar(() {
      if (cantidad <= 0) {
        throw const AppException(
          'La cantidad debe ser mayor que cero.',
          codigo: 400,
        );
      }

      final indice = _store.productos.indexWhere(
        (producto) => producto.id == productoId,
      );

      if (indice == -1) {
        throw const AppException('Producto no encontrado.', codigo: 404);
      }

      final producto = _store.productos[indice];

      final nuevoStock = tipo == TipoMovimiento.entrada
          ? producto.stock + cantidad
          : producto.stock - cantidad;

      if (nuevoStock < 0) {
        throw AppException(
          'Stock insuficiente. Disponible: ${producto.stock} unidades.',
          codigo: 409,
        );
      }

      final movimiento = Movimiento(
        id: _store.generarId('m'),
        productoId: productoId,
        tipo: tipo,
        cantidad: cantidad,
        fecha: DateTime.now(),
        motivo: motivo?.trim(),
      );

      // Actualiza el stock y registra el movimiento.
      // Actualiza las existencias en el almacenamiento compartido.
      final productoActualizado = producto.copyWith(stock: nuevoStock);

      _store.productos[indice] = productoActualizado;
      _store.movimientos.add(movimiento);

      // Devuelve el movimiento y el stock definitivo.
      return (movimiento: movimiento, producto: productoActualizado);
    });
  }
}
