import 'dart:async';

import 'package:dio/dio.dart';

/// Cliente HTTP centralizado para todas las entidades del inventario.
class ApiClient {
  ApiClient._();

  static Dio crear({
    required String urlBase,
    required FutureOr<String?> Function() obtenerToken,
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
            if (options.uri.origin == origen.origin) {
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
      ),
    );

    return dio;
  }
}
