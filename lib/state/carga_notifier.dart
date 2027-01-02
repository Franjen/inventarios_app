import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';

/// Estados disponibles durante una operación.
enum EstadoCarga { inicial, cargando, exitoso, error }

/// Clase base para los proveedores del inventario.
abstract class CargaNotifier extends ChangeNotifier {
  EstadoCarga _estado = EstadoCarga.inicial;
  String? _mensajeError;
  bool _descartado = false;

  EstadoCarga get estado => _estado;
  String? get mensajeError => _mensajeError;

  bool get cargando => _estado == EstadoCarga.cargando;
  bool get tieneError => _estado == EstadoCarga.error;
  bool get exitoso => _estado == EstadoCarga.exitoso;

  /// Ejecuta una operación y notifica sus cambios a la interfaz.
  Future<bool> ejecutar(Future<void> Function() operacion) async {
    if (cargando || _descartado) return false;

    _estado = EstadoCarga.cargando;
    _mensajeError = null;
    notifyListeners();

    try {
      await operacion();
      if (_descartado) return false;

      _estado = EstadoCarga.exitoso;
      return true;
    } on AppException catch (error) {
      _mensajeError = error.mensaje;
      _estado = EstadoCarga.error;
      return false;
    } catch (_) {
      _mensajeError = 'Ocurrió un error inesperado.';
      _estado = EstadoCarga.error;
      return false;
    } finally {
      notifyListeners();
    }
  }

  /// Una operación tardía no debe notificar un proveedor ya descartado.
  @override
  void notifyListeners() {
    if (!_descartado) super.notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }

  /// Limpia los errores de una operación anterior.
  void limpiarError() {
    _mensajeError = null;

    if (_estado == EstadoCarga.error) {
      _estado = EstadoCarga.inicial;
    }

    notifyListeners();
  }
}
