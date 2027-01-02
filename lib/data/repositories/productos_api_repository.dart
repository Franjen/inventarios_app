import 'package:dio/dio.dart';

import '../../core/errors/app_exception.dart';
import '../../core/network/network.dart';
import '../models/models.dart';
import 'productos_repository.dart';

/// Implementación REST de productos mediante el cliente Dio compartido.
class ProductosApiRepository implements ProductosRepository {
  ProductosApiRepository(this._dio);

  final Dio _dio;
  static const _ruta = '/productos';

  int _identificador(String id) {
    final numero = int.tryParse(id);
    if (numero == null || numero <= 0 || numero > 2147483647) {
      throw const AppException('Identificador inválido.', codigo: 400);
    }
    return numero;
  }

  Producto _convertir(Object? datos) {
    if (datos is! Map<String, dynamic>) {
      throw const AppException('Respuesta de producto inválida.');
    }
    return Producto.fromJson(datos);
  }

  /// Mantiene los errores HTTP fuera de los widgets y de Provider.
  Future<T> _ejecutar<T>(
    Future<T> Function() accion, {
    String? conflicto,
  }) async {
    try {
      return await accion();
    } on DioException catch (error) {
      throw ApiErrors.traducir(error, conflicto: conflicto);
    }
  }

  @override
  Future<PaginaProductos> listarPagina({
    int pagina = 1,
    int limite = 10,
    String? busqueda,
    String? categoriaId,
  }) {
    return _ejecutar(() async {
      final consulta = busqueda?.trim() ?? '';
      if (pagina < 1 ||
          pagina > 1000000 ||
          limite < 1 ||
          limite > 100 ||
          consulta.length > 120) {
        throw const AppException(
          'Parámetros de búsqueda inválidos.',
          codigo: 400,
        );
      }

      final respuesta = await _dio.get<dynamic>(
        _ruta,
        queryParameters: <String, dynamic>{
          'page': pagina,
          'limit': limite,
          if (consulta.isNotEmpty) 'search': consulta,
          if (categoriaId != null) 'categoriaId': _identificador(categoriaId),
        },
      );
      final datos = respuesta.data;
      if (datos is! Map<String, dynamic>) {
        throw const AppException('Listado paginado de productos inválido.');
      }
      final resultado = PaginaProductos.fromJson(datos);
      if (resultado.pagina != pagina || resultado.limite != limite) {
        throw const AppException('Paginación inesperada en la respuesta.');
      }
      return resultado;
    });
  }

  /// Consulta completa para consumidores que lo requieran explícitamente.
  /// El listado principal usa listarPagina y no descarga todo el inventario.
  @override
  Future<List<Producto>> listar() async {
    final productos = <Producto>[];
    var pagina = 1;
    PaginaProductos resultado;
    do {
      resultado = await listarPagina(pagina: pagina, limite: 100);
      productos.addAll(resultado.productos);
      pagina++;
    } while (pagina <= resultado.totalPaginas);
    return List<Producto>.unmodifiable(productos);
  }

  @override
  Future<Producto> obtener(String id) {
    return _ejecutar(() async {
      final respuesta = await _dio.get<dynamic>('$_ruta/${_identificador(id)}');
      return _convertir(respuesta.data);
    });
  }

  @override
  Future<Producto> crear(Producto producto) {
    return _ejecutar(
      () async {
        final respuesta = await _dio.post<dynamic>(
          _ruta,
          data: producto.toJson(),
        );
        return _convertir(respuesta.data);
      },
      conflicto:
          'El código ya existe o la categoría seleccionada no es válida.',
    );
  }

  @override
  Future<Producto> actualizar(Producto producto) {
    return _ejecutar(
      () async {
        final respuesta = await _dio.patch<dynamic>(
          '$_ruta/${_identificador(producto.id)}',
          data: producto.toJson(actualizar: true),
        );
        return _convertir(respuesta.data);
      },
      conflicto:
          'El código ya existe o la categoría seleccionada no es válida.',
    );
  }

  @override
  Future<void> eliminar(String id) {
    return _ejecutar<void>(
      () async {
        await _dio.delete<dynamic>('$_ruta/${_identificador(id)}');
      },
      conflicto:
          'No se puede eliminar un producto con movimientos registrados.',
    );
  }
}
