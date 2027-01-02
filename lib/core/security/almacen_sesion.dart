/// Contrato para conservar únicamente el token recibido del servidor.
abstract interface class AlmacenSesion {
  Future<String?> leer();
  Future<void> guardar(String token);
  Future<void> borrar();
}

/// Implementación en memoria para pruebas y prototipo, sin persistencia.
class AlmacenSesionMemoria implements AlmacenSesion {
  String? _token;

  @override
  Future<String?> leer() async => _token;

  @override
  Future<void> guardar(String token) async {
    _token = token;
  }

  @override
  Future<void> borrar() async {
    _token = null;
  }
}
