import 'package:flutter_test/flutter_test.dart';

import 'package:inventarios_app/core/errors/app_exception.dart';
import 'package:inventarios_app/core/security/security.dart';
import 'package:inventarios_app/data/models/models.dart';
import 'package:inventarios_app/data/repositories/repositories.dart';
import 'package:inventarios_app/state/state.dart';

const _usuario = Usuario(
  id: '7',
  nombre: 'Usuario de prueba',
  email: 'prueba@example.invalid',
  rol: RolUsuario.bodeguero,
);

/// Repositorio de pruebas independiente de la API real.
class _AuthFalso implements AuthRepository {
  AppException? error;
  int consultas = 0;

  @override
  Future<SesionAutenticada> iniciar({
    required String email,
    required String password,
  }) async {
    if (error != null) throw error!;
    return const SesionAutenticada(usuario: _usuario, token: 'token-ficticio');
  }

  @override
  Future<Usuario> perfil() async {
    consultas++;
    if (error != null) throw error!;
    return _usuario;
  }

  @override
  Future<Usuario> registrar({
    required String nombre,
    required String email,
    required String password,
  }) async => _usuario;
}

class _AlmacenConFallo extends AlmacenSesionMemoria {
  bool fallar = true;

  @override
  Future<void> borrar() async {
    if (fallar) throw StateError('Error sintético de almacenamiento');
    await super.borrar();
  }
}

void main() {
  late AlmacenSesionMemoria almacen;
  late TokenSesion token;
  late _AuthFalso repo;
  late SesionProvider sesion;

  setUp(() {
    almacen = AlmacenSesionMemoria();
    token = TokenSesion();
    repo = _AuthFalso();
    sesion = SesionProvider(almacen, token, repo);
  });
  tearDown(() => sesion.dispose());

  test('Sin token inicia sin sesión y no consulta perfil', () async {
    await sesion.restaurar();
    expect(sesion.estado, EstadoSesion.sinSesion);
    expect(repo.consultas, 0);
  });

  test('Inicio persiste solo token y conserva el rol real', () async {
    await sesion.restaurar();
    await sesion.iniciar(
      email: 'prueba@example.invalid',
      password: 'solo-prueba-local',
    );
    expect(sesion.autenticada, isTrue);
    expect(sesion.usuario?.esBodeguero, isTrue);
    expect(await almacen.leer(), 'token-ficticio');
    expect(token.valor, 'token-ficticio');
  });

  test('Restauración verifica el usuario mediante me', () async {
    await almacen.guardar('token-ficticio');
    await sesion.restaurar();
    expect(sesion.autenticada, isTrue);
    expect(repo.consultas, 1);
  });

  test('Token expirado durante restauración se borra', () async {
    await almacen.guardar('token-expirado-ficticio');
    repo.error = const AppException('Expirado', codigo: 401);
    await sesion.restaurar();
    expect(sesion.estado, EstadoSesion.sinSesion);
    expect(await almacen.leer(), isNull);
    expect(token.valor, isNull);
  });

  test(
    'Error de red no descarta el token persistido y permite reintentar',
    () async {
      await almacen.guardar('token-ficticio');
      repo.error = const AppException('Sin conexión');
      await sesion.restaurar();
      expect(sesion.estado, EstadoSesion.errorRestauracion);
      expect(await almacen.leer(), 'token-ficticio');
      expect(token.valor, isNull);
      repo.error = null;
      await sesion.restaurar();
      expect(sesion.autenticada, isTrue);
    },
  );

  test('Cerrar sesión elimina el usuario y el token', () async {
    await almacen.guardar('token-ficticio');
    await sesion.restaurar();
    await sesion.cerrar();
    expect(sesion.usuario, isNull);
    expect(await almacen.leer(), isNull);
    expect(sesion.estado, EstadoSesion.sinSesion);
  });

  test('Una respuesta 401 de otro token no cierra la sesión', () async {
    await almacen.guardar('token-ficticio');
    await sesion.restaurar();
    token.notificarExpiracion('token-anterior-ficticio');
    expect(sesion.autenticada, isTrue);
  });

  test('Una respuesta 401 del token actual cierra automáticamente', () async {
    await almacen.guardar('token-ficticio');
    await sesion.restaurar();
    token.notificarExpiracion('token-ficticio');
    await Future<void>.delayed(Duration.zero);
    expect(sesion.estado, EstadoSesion.sinSesion);
    expect(await almacen.leer(), isNull);
  });

  test('Login incorrecto no persiste el token', () async {
    await sesion.restaurar();
    repo.error = const AppException('Credenciales incorrectas', codigo: 401);
    await expectLater(
      sesion.iniciar(
        email: 'prueba@example.invalid',
        password: 'solo-prueba-local',
      ),
      throwsA(isA<AppException>()),
    );
    expect(sesion.estado, EstadoSesion.sinSesion);
    expect(await almacen.leer(), isNull);
  });

  test('Registro no abre sesión ni conserva credenciales', () async {
    await sesion.restaurar();
    expect(
      (await sesion.registrar(
        nombre: 'Usuario',
        email: 'prueba@example.invalid',
        password: 'solo-prueba-local',
      )).esBodeguero,
      isTrue,
    );
    expect(sesion.autenticada, isFalse);
    expect(await almacen.leer(), isNull);
  });

  test(
    'Modo real no admite autenticar mediante el callback simulado',
    () async {
      await sesion.restaurar();
      sesion.iniciarSimulada(_usuario);
      expect(sesion.autenticada, isFalse);
    },
  );

  test(
    'Fallo al eliminar token mantiene cerrado el acceso y permite reintentar',
    () async {
      final defectuoso = _AlmacenConFallo();
      final otra = SesionProvider(defectuoso, TokenSesion(), repo);
      addTearDown(otra.dispose);
      await defectuoso.guardar('token-ficticio');
      await otra.restaurar();
      await otra.cerrar();
      expect(otra.estado, EstadoSesion.errorCierre);
      expect(otra.autenticada, isFalse);
      await otra.restaurar();
      expect(otra.autenticada, isFalse);
      defectuoso.fallar = false;
      await otra.cerrar();
      expect(otra.estado, EstadoSesion.sinSesion);
      expect(await defectuoso.leer(), isNull);
    },
  );
}
