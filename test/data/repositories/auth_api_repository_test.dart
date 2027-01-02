import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:inventarios_app/core/errors/app_exception.dart';
import 'package:inventarios_app/core/network/network.dart';
import 'package:inventarios_app/data/repositories/repositories.dart';

void main() {
  late HttpServer servidor;
  late Dio dio;
  late AuthRepository repo;
  late int estado;
  late dynamic respuesta;
  late String ruta;
  late String metodo;
  late Map<String, dynamic> cuerpo;
  late String? autorizacion;
  late List<String> expirados;
  const perfil = {
    'id': 7,
    'nombre': 'Usuario de prueba',
    'email': 'prueba@example.invalid',
    'rol': 'BODEGUERO',
  };

  setUp(() async {
    estado = 200;
    expirados = [];
    respuesta = {
      'accessToken': 'token-ficticio-local',
      'tokenType': 'Bearer',
      'usuario': perfil,
    };
    servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    servidor.listen((solicitud) async {
      ruta = solicitud.uri.path;
      metodo = solicitud.method;
      autorizacion = solicitud.headers.value('authorization');
      final datos = await utf8.decoder.bind(solicitud).join();
      cuerpo = datos.isEmpty ? {} : jsonDecode(datos) as Map<String, dynamic>;
      solicitud.response.statusCode = estado;
      solicitud.response.headers.contentType = ContentType.json;
      solicitud.response.write(jsonEncode(respuesta));
      await solicitud.response.close();
    });
    // Valores de prueba sintéticos, sin acceso a ningún servicio externo.
    dio = ApiClient.crear(
      urlBase: 'http://127.0.0.1:${servidor.port}',
      obtenerToken: () => 'token-ficticio-anterior',
      alExpirarSesion: expirados.add,
    );
    repo = AuthApiRepository(dio);
  });

  tearDown(() async {
    dio.close(force: true);
    await servidor.close(force: true);
  });

  Matcher conCodigo(int codigo) =>
      isA<AppException>().having((e) => e.codigo, 'codigo', codigo);

  test('Login normaliza correo y no envía una autorización anterior', () async {
    final sesion = await repo.iniciar(
      email: ' PRUEBA@EXAMPLE.INVALID ',
      password: 'solo-prueba-local',
    );
    expect(sesion.usuario.esBodeguero, isTrue);
    expect(sesion.token, 'token-ficticio-local');
    expect(ruta, '/auth/login');
    expect(metodo, 'POST');
    expect(cuerpo.keys.toSet(), {'email', 'password'});
    expect(cuerpo['email'], 'prueba@example.invalid');
    expect(autorizacion, isNull);
  });

  test('Login 401 no invalida otra sesión', () async {
    estado = 401;
    respuesta = {'message': 'Credenciales incorrectas'};
    await expectLater(
      repo.iniciar(
        email: 'prueba@example.invalid',
        password: 'solo-prueba-local',
      ),
      throwsA(conCodigo(401)),
    );
    expect(expirados, isEmpty);
  });

  test('Rechaza una respuesta de login sin bearer válido', () async {
    respuesta = {'accessToken': '', 'tokenType': 'Bearer', 'usuario': perfil};
    await expectLater(
      repo.iniciar(
        email: 'prueba@example.invalid',
        password: 'solo-prueba-local',
      ),
      throwsA(isA<AppException>()),
    );
  });

  test('Registro no envía rol ni token y recibe BODEGUERO', () async {
    estado = 201;
    respuesta = perfil;
    final usuario = await repo.registrar(
      nombre: ' Usuario de prueba ',
      email: ' PRUEBA@EXAMPLE.INVALID ',
      password: 'solo-prueba-local',
    );
    expect(usuario.esBodeguero, isTrue);
    expect(ruta, '/auth/register');
    expect(cuerpo.keys.toSet(), {'nombre', 'email', 'password'});
    expect(cuerpo['nombre'], 'Usuario de prueba');
    expect(autorizacion, isNull);
  });

  test('Registro rechaza rol ADMIN devuelto de forma inesperada', () async {
    estado = 201;
    respuesta = {...perfil, 'rol': 'ADMIN'};
    await expectLater(
      repo.registrar(
        nombre: 'Usuario',
        email: 'prueba@example.invalid',
        password: 'solo-prueba-local',
      ),
      throwsA(isA<AppException>()),
    );
  });

  test('Registro traduce conflicto de correo 409', () async {
    estado = 409;
    respuesta = {'message': 'Duplicado'};
    await expectLater(
      repo.registrar(
        nombre: 'Usuario',
        email: 'prueba@example.invalid',
        password: 'solo-prueba-local',
      ),
      throwsA(conCodigo(409)),
    );
  });

  test('GET me recibe el perfil y manda Bearer', () async {
    respuesta = perfil;
    expect((await repo.perfil()).id, '7');
    expect(ruta, '/auth/me');
    expect(metodo, 'GET');
    expect(autorizacion, 'Bearer token-ficticio-anterior');
  });

  test('GET me 401 notifica el token que originó la solicitud', () async {
    estado = 401;
    respuesta = {'message': 'Expirado'};
    await expectLater(repo.perfil(), throwsA(conCodigo(401)));
    expect(expirados, ['token-ficticio-anterior']);
  });

  test('HTTP 403 no provoca cierre de sesión', () async {
    estado = 403;
    respuesta = {'message': 'Sin permisos'};
    await expectLater(repo.perfil(), throwsA(conCodigo(403)));
    expect(expirados, isEmpty);
  });

  test('HTTP 429 traduce el límite de intentos', () async {
    estado = 429;
    respuesta = {'message': 'Rate limit'};
    await expectLater(
      repo.iniciar(
        email: 'prueba@example.invalid',
        password: 'solo-prueba-local',
      ),
      throwsA(conCodigo(429)),
    );
    expect(expirados, isEmpty);
  });
}
