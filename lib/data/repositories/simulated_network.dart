import '../../core/errors/app_exception.dart';

/// Simula las peticiones que posteriormente realizará Dio.
class SimulatedNetwork {
  SimulatedNetwork({
    this.latencia = const Duration(milliseconds: 500),
    this.simularError = false,
  });

  Duration latencia;
  bool simularError;

  Future<T> ejecutar<T>(T Function() operacion) async {
    await Future<void>.delayed(latencia);

    if (simularError) {
      throw const AppException(
        'No se pudo conectar con el servidor.',
        codigo: 503,
      );
    }

    return operacion();
  }
}
