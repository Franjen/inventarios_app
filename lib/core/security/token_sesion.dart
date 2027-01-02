/// Mantiene el token vigente en memoria para el interceptor de Dio.
/// No guarda contraseñas ni determina permisos a partir del JWT.
class TokenSesion {
  String? valor;
  void Function(String token)? alExpirar;

  /// Una respuesta tardía de una sesión anterior no cierra la nueva sesión.
  void notificarExpiracion(String token) {
    if (valor == token) alExpirar?.call(token);
  }
}
