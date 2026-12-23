import '../models/models.dart';
import 'mock_data.dart';

/// Almacenamiento temporal compartido por los repositorios.
/// Los cambios permanecen en memoria durante la ejecución.
class InventarioStore {
  final List<Categoria> categorias = List<Categoria>.of(MockData.categorias);

  final List<Producto> productos = List<Producto>.of(MockData.productos);

  final List<Movimiento> movimientos = List<Movimiento>.of(
    MockData.movimientos,
  );

  int _secuencia = 0;

  /// Genera identificadores temporales para los registros.
  String generarId(String prefijo) {
    _secuencia++;

    return '$prefijo${DateTime.now().microsecondsSinceEpoch}_$_secuencia';
  }
}
