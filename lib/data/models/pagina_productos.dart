import '../../core/errors/app_exception.dart';
import 'producto.dart';

/// Respuesta paginada del endpoint GET /productos.
class PaginaProductos {
  PaginaProductos({
    required List<Producto> productos,
    required this.total,
    required this.pagina,
    required this.limite,
    required this.totalPaginas,
  }) : productos = List<Producto>.unmodifiable(productos);

  final List<Producto> productos;
  final int total;
  final int pagina;
  final int limite;
  final int totalPaginas;

  factory PaginaProductos.fromJson(Map<String, dynamic> json) {
    final datos = json['data'];
    final meta = json['meta'];
    if (datos is! List || meta is! Map<String, dynamic>) {
      throw const AppException('Listado paginado de productos inválido.');
    }

    final total = meta['total'];
    final pagina = meta['page'];
    final limite = meta['limit'];
    final totalPaginas = meta['totalPages'];
    if (total is! int ||
        total < 0 ||
        pagina is! int ||
        pagina < 1 ||
        limite is! int ||
        limite < 1 ||
        totalPaginas is! int ||
        totalPaginas < 0 ||
        datos.length > limite ||
        totalPaginas != (total / limite).ceil()) {
      throw const AppException('Metadatos de paginación inválidos.');
    }

    return PaginaProductos(
      productos: datos.map((dato) {
        if (dato is! Map<String, dynamic>) {
          throw const AppException('Respuesta de producto inválida.');
        }
        return Producto.fromJson(dato);
      }).toList(),
      total: total,
      pagina: pagina,
      limite: limite,
      totalPaginas: totalPaginas,
    );
  }
}
