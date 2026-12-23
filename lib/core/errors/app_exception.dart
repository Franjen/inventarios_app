/// Representa los errores controlados del inventario.
class AppException implements Exception {
  final String mensaje;
  final int? codigo;

  const AppException(this.mensaje, {this.codigo});

  @override
  String toString() => mensaje;
}
