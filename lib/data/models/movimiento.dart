import 'enums.dart';

class Movimiento {
  const Movimiento({
    required this.id,
    required this.productoId,
    required this.tipo,
    required this.cantidad,
    required this.fecha,
    this.motivo,
  });

  final String id;
  final String productoId;
  final TipoMovimiento tipo;
  final int cantidad;
  final DateTime fecha;
  final String? motivo;

  int get variacionStock {
    return tipo == TipoMovimiento.entrada ? cantidad : -cantidad;
  }
}
