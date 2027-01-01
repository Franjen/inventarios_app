import 'package:flutter/foundation.dart';

/// Configuración pública de la conexión con la API.
class ApiConfig {
  ApiConfig._();

  static const urlBase = String.fromEnvironment('API_BASE_URL');

  static bool get modoReal => urlBase.isNotEmpty;

  // Sesión provisional de desarrollo, únicamente en memoria.
  static String? _tokenTemporal;

  static String? get tokenTemporal => kDebugMode ? _tokenTemporal : null;

  /// Recibe un token en ejecución; nunca se define en el código o al compilar.
  /// En la tarea 07 se sustituye por el proveedor de sesión definitivo.
  static void guardarTokenTemporal(String token) {
    if (!kDebugMode) {
      throw StateError('La sesión temporal solo se admite en desarrollo.');
    }
    _tokenTemporal = token;
  }

  /// Elimina el token temporal al terminar la prueba.
  static void borrarTokenTemporal() {
    _tokenTemporal = null;
  }
}
