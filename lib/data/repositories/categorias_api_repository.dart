import 'package:dio/dio.dart';

import '../../core/errors/app_exception.dart';
import '../../core/network/network.dart';
import '../models/models.dart';
import 'categorias_repository.dart';

/// Implementación real de categorías mediante la API de NestJS.
class CategoriasApiRepository implements CategoriasRepository {
  CategoriasApiRepository(this._dio);

  final Dio _dio;

  static const _ruta = '/categorias';

  /// Valida que el identificador sea compatible con Prisma.
  String _rutaId(String id) {
    final numero = int.tryParse(id);

    if (numero == null || numero <= 0) {
      throw const AppException('Identificador inválido.', codigo: 400);
    }

    return '$_ruta/$numero';
  }

  Categoria _convertir(Object? datos) {
    if (datos is! Map<String, dynamic>) {
      throw const AppException('Respuesta de categoría inválida.');
    }

    return Categoria.fromJson(datos);
  }

  /// Centraliza la traducción de errores de Dio.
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
  Future<List<Categoria>> listar() {
    return _ejecutar(() async {
      final respuesta = await _dio.get<dynamic>(_ruta);
      final datos = respuesta.data;

      if (datos is! List) {
        throw const AppException('Listado de categorías inválido.');
      }

      return datos.map(_convertir).toList();
    });
  }

  @override
  Future<Categoria> obtener(String id) {
    return _ejecutar(() async {
      final respuesta = await _dio.get<dynamic>(_rutaId(id));
      return _convertir(respuesta.data);
    });
  }

  @override
  Future<Categoria> crear(Categoria categoria) {
    return _ejecutar(() async {
      final respuesta = await _dio.post<dynamic>(
        _ruta,
        data: categoria.toJson(),
      );

      return _convertir(respuesta.data);
    }, conflicto: 'Ya existe una categoría con ese nombre.');
  }

  @override
  Future<Categoria> actualizar(Categoria categoria) {
    return _ejecutar(() async {
      final respuesta = await _dio.patch<dynamic>(
        _rutaId(categoria.id),
        data: categoria.toJson(actualizar: true),
      );

      return _convertir(respuesta.data);
    }, conflicto: 'Ya existe una categoría con ese nombre.');
  }

  @override
  Future<void> eliminar(String id) {
    return _ejecutar<void>(
      () async {
        await _dio.delete<dynamic>(_rutaId(id));
      },
      conflicto: 'No se puede eliminar una categoría con productos asociados.',
    );
  }
}
