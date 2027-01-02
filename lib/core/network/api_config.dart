/// Configuración pública de la conexión con la API.
class ApiConfig {
  ApiConfig._();

  static const urlBase = String.fromEnvironment('API_BASE_URL');
  static bool get modoReal => urlBase.isNotEmpty;
}
