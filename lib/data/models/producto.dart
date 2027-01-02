import '../../core/errors/app_exception.dart';
import 'enums.dart';

/// Producto tecnológico devuelto por Prisma o utilizado en el prototipo.
class Producto {
  const Producto({
    required this.id,
    required this.codigo,
    required this.nombre,
    this.descripcion,
    this.marca,
    this.activo = true,
    this.categoriaNombre,
    required this.precio,
    required this.stock,
    required this.stockMinimo,
    required this.categoriaId,
  });

  final String id;
  final String codigo;
  final String nombre;
  final String? descripcion;
  final String? marca;
  final bool activo;
  final String? categoriaNombre;
  final double precio;
  final int stock;
  final int stockMinimo;
  final String categoriaId;

  /// Prisma serializa Decimal como texto; también admitimos números JSON.
  factory Producto.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final sku = json['sku'];
    final nombre = json['nombre'];
    final descripcion = json['descripcion'];
    final marca = json['marca'];
    final precioJson = json['precio'];
    final precio = precioJson is num
        ? precioJson.toDouble()
        : precioJson is String
        ? double.tryParse(precioJson)
        : null;
    final stock = json['stock'];
    final stockMinimo = json['stockMinimo'];
    final categoriaId = json['categoriaId'];
    final activo = json['activo'];
    final categoria = json['categoria'];

    if (id is! int ||
        id <= 0 ||
        sku is! String ||
        nombre is! String ||
        precio == null ||
        !precio.isFinite ||
        precio <= 0 ||
        stock is! int ||
        stock < 0 ||
        stockMinimo is! int ||
        stockMinimo < 0 ||
        categoriaId is! int ||
        categoriaId <= 0 ||
        (descripcion != null && descripcion is! String) ||
        (marca != null && marca is! String) ||
        (activo != null && activo is! bool)) {
      throw const AppException('Respuesta de producto inválida.');
    }

    final categoriaNombre = categoria is Map<String, dynamic>
        ? categoria['nombre']
        : null;

    return Producto(
      id: id.toString(),
      codigo: sku,
      nombre: nombre,
      descripcion: descripcion as String?,
      marca: marca as String?,
      activo: activo as bool? ?? true,
      categoriaNombre: categoriaNombre is String ? categoriaNombre : null,
      precio: precio,
      stock: stock,
      stockMinimo: stockMinimo,
      categoriaId: categoriaId.toString(),
    );
  }

  /// Convierte al DTO de NestJS sin incluir ID ni stock.
  /// Marca y activo no se modifican en edición porque el formulario
  /// del examen no contiene esos controles.
  Map<String, dynamic> toJson({bool actualizar = false}) {
    final categoria = int.tryParse(categoriaId);
    if (categoria == null || categoria <= 0 || categoria > 2147483647) {
      throw const AppException('Seleccione una categoría válida.', codigo: 400);
    }

    return {
      'sku': codigo.trim().toUpperCase(),
      'nombre': nombre.trim(),
      'descripcion': descripcion?.trim(),
      'precio': precio,
      'stockMinimo': stockMinimo,
      'categoriaId': categoria,
      if (!actualizar && marca != null) 'marca': marca?.trim(),
      if (!actualizar) 'activo': activo,
    };
  }

  EstadoProducto get estado {
    if (stock <= 0) {
      return EstadoProducto.agotado;
    }
    if (stock <= stockMinimo) {
      return EstadoProducto.stockBajo;
    }
    return EstadoProducto.disponible;
  }

  Producto copyWith({
    String? id,
    String? codigo,
    String? nombre,
    String? descripcion,
    String? marca,
    bool? activo,
    String? categoriaNombre,
    double? precio,
    int? stock,
    int? stockMinimo,
    String? categoriaId,
  }) {
    return Producto(
      id: id ?? this.id,
      codigo: codigo ?? this.codigo,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      marca: marca ?? this.marca,
      activo: activo ?? this.activo,
      categoriaNombre: categoriaNombre ?? this.categoriaNombre,
      precio: precio ?? this.precio,
      stock: stock ?? this.stock,
      stockMinimo: stockMinimo ?? this.stockMinimo,
      categoriaId: categoriaId ?? this.categoriaId,
    );
  }
}
