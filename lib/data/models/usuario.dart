import 'enums.dart';

class Usuario {
  const Usuario({
    required this.id,
    required this.nombre,
    required this.email,
    required this.rol,
  });

  final String id;
  final String nombre;
  final String email;
  final RolUsuario rol;

  /// Lee el perfil público devuelto por NestJS, sin datos sensibles.
  factory Usuario.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final nombre = json['nombre'];
    final email = json['email'];

    if (id is! int || id <= 0 || nombre is! String || email is! String) {
      throw const FormatException('Perfil de usuario inválido.');
    }

    final rol = switch (json['rol']) {
      'ADMIN' => RolUsuario.admin,
      'BODEGUERO' => RolUsuario.bodeguero,
      _ => throw const FormatException('Rol de usuario desconocido.'),
    };

    return Usuario(id: id.toString(), nombre: nombre, email: email, rol: rol);
  }

  bool get esAdmin => rol == RolUsuario.admin;

  bool get esBodeguero => rol == RolUsuario.bodeguero;
}
