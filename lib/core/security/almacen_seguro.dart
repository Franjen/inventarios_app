import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'almacen_sesion.dart';

/// Utiliza el almacenamiento protegido de la plataforma, no contraseñas.
class AlmacenSeguro implements AlmacenSesion {
  AlmacenSeguro([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;
  static const _clave = 'inventarios.sesion.access_token';

  @override
  Future<String?> leer() => _storage.read(key: _clave);

  @override
  Future<void> guardar(String token) =>
      _storage.write(key: _clave, value: token);

  @override
  Future<void> borrar() => _storage.delete(key: _clave);
}
