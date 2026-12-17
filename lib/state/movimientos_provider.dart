import '../data/models/models.dart';
import '../data/repositories/repositories.dart';
import 'carga_notifier.dart';
import 'productos_provider.dart';

/// Administra el historial de entradas y salidas.
class MovimientosProvider extends CargaNotifier {
  MovimientosProvider(this._repository, this._productosProvider);

  final MovimientosRepository _repository;
  final ProductosProvider _productosProvider;

  List<Movimiento> _movimientos = [];

  List<Movimiento> get movimientos =>
      List<Movimiento>.unmodifiable(_movimientos);

  Future<bool> cargar() {
    return ejecutar(() async {
      _movimientos = await _repository.listar();
    });
  }

  Future<bool> registrar({
    required String productoId,
    required TipoMovimiento tipo,
    required int cantidad,
    String? motivo,
  }) {
    return ejecutar(() async {
      final movimiento = await _repository.registrar(
        productoId: productoId,
        tipo: tipo,
        cantidad: cantidad,
        motivo: motivo,
      );

      _movimientos = [movimiento, ..._movimientos];

      // Sincroniza las existencias de los productos.
      _productosProvider.aplicarMovimiento(movimiento);
    });
  }
}
