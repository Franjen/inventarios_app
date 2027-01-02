import 'usuario.dart';

/// Respuesta validada del inicio de sesión. Nunca se imprime el token.
class SesionAutenticada {
  const SesionAutenticada({required this.usuario, required this.token});

  final Usuario usuario;
  final String token;
}
