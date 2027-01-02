import 'package:dio/dio.dart';

import '../../core/errors/app_exception.dart';
import '../../core/network/network.dart';
import '../models/models.dart';
import 'auth_repository.dart';

/// Utiliza exclusivamente los endpoints públicos y protegidos de NestJS.
class AuthApiRepository implements AuthRepository {
  AuthApiRepository(this._dio);

  final Dio _dio;

  @override
  Future<SesionAutenticada> iniciar({
    required String email,
    required String password,
  }) async {
    try {
      final respuesta = await _dio.post<dynamic>(
        '/auth/login',
        data: {'email': email.trim().toLowerCase(), 'password': password},
      );
      final datos = respuesta.data;
      if (datos is! Map<String, dynamic> ||
          datos['accessToken'] is! String ||
          (datos['accessToken'] as String).trim().isEmpty ||
          datos['tokenType'] != 'Bearer') {
        throw const AppException('Respuesta de autenticación inválida.');
      }
      return SesionAutenticada(
        usuario: _leerUsuario(datos['usuario']),
        token: datos['accessToken'] as String,
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        throw const AppException(
          'Correo o contraseña incorrectos.',
          codigo: 401,
        );
      }
      throw ApiErrors.traducir(error);
    }
  }

  @override
  Future<Usuario> registrar({
    required String nombre,
    required String email,
    required String password,
  }) async {
    try {
      // El servidor asigna BODEGUERO; el cliente nunca envía un rol.
      final respuesta = await _dio.post<dynamic>(
        '/auth/register',
        data: {
          'nombre': nombre.trim(),
          'email': email.trim().toLowerCase(),
          'password': password,
        },
      );
      final usuario = _leerUsuario(respuesta.data);
      if (!usuario.esBodeguero) {
        throw const AppException('El registro devolvió un rol no permitido.');
      }
      return usuario;
    } on DioException catch (error) {
      throw ApiErrors.traducir(
        error,
        conflicto: 'El correo electrónico ya está registrado.',
      );
    }
  }

  @override
  Future<Usuario> perfil() async {
    try {
      final respuesta = await _dio.get<dynamic>('/auth/me');
      return _leerUsuario(respuesta.data);
    } on DioException catch (error) {
      throw ApiErrors.traducir(error);
    }
  }

  /// Rechaza formatos incorrectos y roles que la API no reconoce.
  Usuario _leerUsuario(dynamic datos) {
    if (datos is! Map<String, dynamic>) {
      throw const AppException('Perfil de usuario inválido.');
    }
    try {
      return Usuario.fromJson(datos);
    } on FormatException {
      throw const AppException('Perfil de usuario inválido.');
    }
  }
}
