import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/errors/app_exception.dart';
import '../../core/network/network.dart';
import '../models/models.dart';

/// Puente provisional para probar categorías y productos con la API.
/// No persiste credenciales. Se reemplaza por AuthRepository en la tarea 07.
class SesionTemporalRepository {
  SesionTemporalRepository(this._dio);

  final Dio _dio;

  Future<Usuario> iniciar({
    required String email,
    required String password,
  }) async {
    if (!kDebugMode) {
      throw const AppException(
        'La sesión provisional solo se admite en desarrollo.',
      );
    }

    // Impide reutilizar una sesión anterior tras un inicio fallido.
    ApiConfig.borrarTokenTemporal();

    try {
      final respuesta = await _dio.post<dynamic>(
        '/auth/login',
        data: {'email': email.trim().toLowerCase(), 'password': password},
      );

      final datos = respuesta.data;

      if (datos is! Map<String, dynamic> ||
          datos['accessToken'] is! String ||
          (datos['accessToken'] as String).isEmpty ||
          datos['tokenType'] != 'Bearer' ||
          datos['usuario'] is! Map<String, dynamic>) {
        throw const AppException('Respuesta de autenticación inválida.');
      }

      final usuario = Usuario.fromJson(
        datos['usuario'] as Map<String, dynamic>,
      );

      // El token solo se conserva en memoria y nunca se imprime.
      ApiConfig.guardarTokenTemporal(datos['accessToken'] as String);

      return usuario;
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        throw const AppException(
          'Correo o contraseña incorrectos.',
          codigo: 401,
        );
      }
      throw ApiErrors.traducir(error);
    } on FormatException {
      throw const AppException('Perfil de usuario inválido.');
    }
  }
}
