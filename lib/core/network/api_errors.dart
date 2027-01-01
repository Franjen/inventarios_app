import 'package:dio/dio.dart';

import '../errors/app_exception.dart';

/// Traduce errores HTTP y de conexión a mensajes comprensibles.
class ApiErrors {
  ApiErrors._();

  static AppException traducir(DioException error, {String? conflicto}) {
    final codigo = error.response?.statusCode;

    if (codigo != null) {
      final mensaje = switch (codigo) {
        400 => 'Los datos ingresados no son válidos.',
        401 => 'Se requiere autenticación o la sesión ha expirado.',
        403 => 'No tienes permisos para realizar esta operación.',
        404 => 'El registro solicitado no existe.',
        409 => conflicto ?? 'La operación genera un conflicto.',
        429 => 'Demasiadas solicitudes. Intenta más tarde.',
        503 => 'Servicio temporalmente no disponible.',
        >= 500 => 'Ocurrió un error en el servidor.',
        _ => 'No se pudo completar la solicitud.',
      };

      return AppException(mensaje, codigo: codigo);
    }

    final mensaje = switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        'Se agotó el tiempo de espera de la conexión.',
      DioExceptionType.connectionError =>
        'No se pudo conectar con el servidor.',
      DioExceptionType.badCertificate =>
        'No se pudo verificar la seguridad de la conexión.',
      DioExceptionType.cancel => 'La solicitud fue cancelada.',
      _ => 'Ocurrió un error de comunicación.',
    };

    return AppException(mensaje);
  }
}
