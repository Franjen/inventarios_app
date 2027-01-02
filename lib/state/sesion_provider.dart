import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/security/security.dart';
import '../data/models/models.dart';
import '../data/repositories/repositories.dart';

/// Estados de autenticación, separados de los estados de carga del inventario.
enum EstadoSesion {
  restaurando,
  sinSesion,
  iniciando,
  autenticada,
  cerrando,
  errorRestauracion,
  errorCierre,
}

/// Fuente de verdad para identidad, roles y vigencia de la sesión.
class SesionProvider extends ChangeNotifier {
  SesionProvider(this._almacen, this._token, [this._repositorio])
    : _estado = _repositorio == null
          ? EstadoSesion.sinSesion
          : EstadoSesion.restaurando {
    _token.alExpirar = _expirar;
  }

  final AlmacenSesion _almacen;
  final TokenSesion _token;
  final AuthRepository? _repositorio;
  EstadoSesion _estado;
  Usuario? _usuario;
  String? _mensaje;
  int _generacion = 0;
  bool _ocupado = false;
  bool _disposed = false;

  EstadoSesion get estado => _estado;
  bool get modoReal => _repositorio != null;
  Usuario? get usuario => _usuario;
  bool get autenticada =>
      _estado == EstadoSesion.autenticada && _usuario != null;
  String? get mensaje => _mensaje;

  /// Cambia al abrir o cerrar una identidad; invalida caches de inventario.
  int get generacion => _generacion;

  void _notificar() {
    if (!_disposed) notifyListeners();
  }

  /// Recupera el token y verifica identidad y rol consultando GET /auth/me.
  /// Un fallo de conectividad no equivale a una sesión expirada.
  Future<void> restaurar() async {
    final repo = _repositorio;
    if (repo == null ||
        _ocupado ||
        _disposed ||
        autenticada ||
        _estado == EstadoSesion.errorCierre) {
      return;
    }
    _ocupado = true;
    _estado = EstadoSesion.restaurando;
    _mensaje = null;
    _usuario = null;
    _token.valor = null;
    _notificar();
    try {
      final tokenGuardado = await _almacen.leer();
      if (_disposed) return;
      if (tokenGuardado == null || tokenGuardado.isEmpty) {
        _estado = EstadoSesion.sinSesion;
        return;
      }
      // El interceptor lo utiliza solo para consultar el perfil real.
      _token.valor = tokenGuardado;
      final perfil = await repo.perfil();
      if (_disposed) return;
      _usuario = perfil;
      _generacion++;
      _estado = EstadoSesion.autenticada;
    } on AppException catch (error) {
      _token.valor = null;
      if (error.codigo == 401) {
        await _borrarSesion('Tu sesión ha expirado. Inicia sesión nuevamente.');
      } else {
        _estado = EstadoSesion.errorRestauracion;
        _mensaje = error.mensaje;
      }
    } catch (_) {
      _token.valor = null;
      _estado = EstadoSesion.errorRestauracion;
      _mensaje = 'No se pudo recuperar la sesión. Intenta nuevamente.';
    } finally {
      _ocupado = false;
      _notificar();
    }
  }

  /// Autentica y persiste solo el token, sin almacenar el correo o contraseña.
  Future<Usuario> iniciar({
    required String email,
    required String password,
  }) async {
    final repo = _repositorio;
    if (repo == null ||
        _ocupado ||
        _disposed ||
        _estado != EstadoSesion.sinSesion) {
      throw const AppException('No se puede iniciar sesión en este momento.');
    }
    _ocupado = true;
    _estado = EstadoSesion.iniciando;
    _mensaje = null;
    _notificar();
    try {
      final sesion = await repo.iniciar(email: email, password: password);
      if (_disposed) {
        throw const AppException('Operación cancelada.');
      }
      await _almacen.guardar(sesion.token);
      if (_disposed) {
        throw const AppException('Operación cancelada.');
      }
      _token.valor = sesion.token;
      _usuario = sesion.usuario;
      _generacion++;
      _estado = EstadoSesion.autenticada;
      return sesion.usuario;
    } on AppException {
      _token.valor = null;
      _usuario = null;
      _estado = EstadoSesion.sinSesion;
      rethrow;
    } catch (_) {
      // Si la persistencia falla, no se abre el inventario; se intenta limpiar.
      _token.valor = null;
      _usuario = null;
      await _borrarSesion('No se pudo conservar la sesión.');
      throw const AppException(
        'No se pudo conservar la sesión de forma segura.',
      );
    } finally {
      _ocupado = false;
      _notificar();
    }
  }

  /// Crea exclusivamente un usuario BODEGUERO; después debe iniciar sesión.
  Future<Usuario> registrar({
    required String nombre,
    required String email,
    required String password,
  }) async {
    final repo = _repositorio;
    if (repo == null ||
        _ocupado ||
        _disposed ||
        _estado != EstadoSesion.sinSesion) {
      throw const AppException('No se puede registrar en este momento.');
    }
    _ocupado = true;
    try {
      return await repo.registrar(
        nombre: nombre,
        email: email,
        password: password,
      );
    } finally {
      _ocupado = false;
    }
  }

  /// Conserva los callbacks del prototipo para regresión, no para modo real.
  void iniciarSimulada(Usuario usuario) {
    if (_repositorio != null || _disposed) return;
    _usuario = usuario;
    _generacion++;
    _estado = EstadoSesion.autenticada;
    _mensaje = null;
    _notificar();
  }

  /// Retira de inmediato el acceso a pantallas protegidas y borra la sesión.
  Future<void> cerrar({String? motivo}) async {
    if (_ocupado || _disposed) return;
    _ocupado = true;
    _token.valor = null;
    if (_usuario != null) _generacion++;
    _usuario = null;
    _estado = EstadoSesion.cerrando;
    _mensaje = motivo;
    _notificar();
    try {
      await _borrarSesion(motivo);
    } finally {
      _ocupado = false;
      _notificar();
    }
  }

  Future<void> _borrarSesion(String? motivo) async {
    _token.valor = null;
    _usuario = null;
    try {
      await _almacen.borrar();
      _estado = EstadoSesion.sinSesion;
      _mensaje = motivo;
    } catch (_) {
      _estado = EstadoSesion.errorCierre;
      _mensaje =
          'No se pudo borrar el almacenamiento. Reintenta cerrar la sesión.';
    }
  }

  /// Solo invalida el token vigente de una sesión autenticada.
  void _expirar(String token) {
    if (autenticada && _token.valor == token) {
      unawaited(
        cerrar(motivo: 'Tu sesión ha expirado. Inicia sesión nuevamente.'),
      );
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _token.alExpirar = null;
    _token.valor = null;
    super.dispose();
  }
}
