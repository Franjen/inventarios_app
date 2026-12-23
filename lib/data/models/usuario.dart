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

  bool get esAdmin => rol == RolUsuario.admin;

  bool get esBodeguero => rol == RolUsuario.bodeguero;
}
