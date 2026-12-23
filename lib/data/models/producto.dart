import 'enums.dart';

class Producto {
  const Producto({
    required this.id,
    required this.codigo,
    required this.nombre,
    this.descripcion,
    required this.precio,
    required this.stock,
    required this.stockMinimo,
    required this.categoriaId,
  });

  final String id;
  final String codigo;
  final String nombre;
  final String? descripcion;
  final double precio;
  final int stock;
  final int stockMinimo;
  final String categoriaId;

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
      precio: precio ?? this.precio,
      stock: stock ?? this.stock,
      stockMinimo: stockMinimo ?? this.stockMinimo,
      categoriaId: categoriaId ?? this.categoriaId,
    );
  }
}
