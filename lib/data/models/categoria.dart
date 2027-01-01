import '../../core/errors/app_exception.dart';

/// Representa una categoría del inventario tecnológico.
class Categoria {
  const Categoria({required this.id, required this.nombre, this.descripcion});

  final String id;
  final String nombre;
  final String? descripcion;

  /// Convierte los identificadores numéricos de Prisma a String.
  factory Categoria.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final nombre = json['nombre'];
    final descripcion = json['descripcion'];

    if (id is! int ||
        id <= 0 ||
        nombre is! String ||
        (descripcion != null && descripcion is! String)) {
      throw const AppException('Respuesta de categoría inválida.');
    }

    return Categoria(
      id: id.toString(),
      nombre: nombre,
      descripcion: descripcion as String?,
    );
  }

  /// Envía únicamente los campos permitidos por el DTO de NestJS.
  Map<String, dynamic> toJson({bool actualizar = false}) {
    return {
      'nombre': nombre.trim(),
      if (descripcion != null || actualizar)
        'descripcion': descripcion?.trim() ?? '',
    };
  }

  Categoria copyWith({String? id, String? nombre, String? descripcion}) {
    return Categoria(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
    );
  }
}
