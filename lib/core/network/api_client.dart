import 'dart:async';

import 'package:dio/dio.dart';

/// Cliente HTTP centralizado para todas las entidades del inventario.
class ApiClient {
  ApiClient._();

  static Dio crear({
    required String urlBase,
    required FutureOr<String?> Function() obtenerToken,
    void Function(String token)? alExpirarSesion,
  }) {
    final origen = Uri.parse(urlBase);

    // HTTP solamente se admite en pruebas locales.
    final esLocal = origen.host == 'localhost' || origen.host == '127.0.0.1';

    if (!origen.hasAuthority ||
        origen.userInfo.isNotEmpty ||
        (origen.scheme != 'https' && !(origen.scheme == 'http' && esLocal))) {
      throw ArgumentError('La URL de la API no es válida.');
    }

    final dio = Dio(
      BaseOptions(
        baseUrl: urlBase,
        connectTimeout: const Duration(seconds: 120),
        receiveTimeout: const Duration(seconds: 120),
        sendTimeout: const Duration(seconds: 30),
        contentType: Headers.jsonContentType,
        followRedirects: false,
        headers: {'Accept': 'application/json'},
      ),
    );

    // Protege el token y evita enviarlo a servidores externos.
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            // Nunca reenvía credenciales a otro origen ni a login o registro.
            options.headers.removeWhere(
              (clave, _) => clave.toLowerCase() == 'authorization',
            );
            if (options.uri.origin == origen.origin &&
                options.uri.path != '/auth/login' &&
                options.uri.path != '/auth/register') {
              final token = await obtenerToken();

              if (token != null && token.isNotEmpty) {
                options.headers['Authorization'] = 'Bearer $token';
              }
            }

            handler.next(options);
          } catch (error) {
            handler.reject(DioException(requestOptions: options, error: error));
          }
        },
        onError: (error, handler) {
          // Un 401 de credenciales incorrectas no invalida otra sesión.
          final solicitud = error.requestOptions;
          final autorizacion = solicitud.headers['Authorization'];
          if (error.response?.statusCode == 401 &&
              solicitud.uri.origin == origen.origin &&
              solicitud.uri.path != '/auth/login' &&
              solicitud.uri.path != '/auth/register' &&
              autorizacion is String &&
              autorizacion.startsWith('Bearer ')) {
            alExpirarSesion?.call(autorizacion.substring(7));
          }
          handler.next(error);
        },
      ),
    );

    return dio;
  }
}
