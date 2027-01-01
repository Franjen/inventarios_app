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
  late SesionTemporalRepository repositorio;
  late int estado;
  late Map<String, dynamic> respuesta;
  late String ruta;
  late String metodo;
  late Map<String, dynamic> cuerpo;

  setUp(() async {
    ApiConfig.borrarTokenTemporal();

    estado = 200;
    // Valores completamente ficticios: no permiten acceder a ningún servicio.
    respuesta = {
      'accessToken': 'respuesta-ficticia',
      'tokenType': 'Bearer',
      'usuario': {
        'id': 7,
        'nombre': 'Usuario de prueba',
        'email': 'usuario@example.invalid',
        'rol': 'ADMIN',
      },
    };

    servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    servidor.listen((solicitud) async {
      ruta = solicitud.uri.path;
      metodo = solicitud.method;
      cuerpo = jsonDecode(
        await utf8.decoder.bind(solicitud).join(),
      ) as Map<String, dynamic>;
      solicitud.response.statusCode = estado;
      solicitud.response.headers.contentType = ContentType.json;
      solicitud.response.write(jsonEncode(respuesta));
      await solicitud.response.close();
    });

    dio = ApiClient.crear(
      urlBase: 'http://127.0.0.1:${servidor.port}',
      obtenerToken: () => ApiConfig.tokenTemporal,
    );

    repositorio = SesionTemporalRepository(dio);
  });

  tearDown(() async {
    ApiConfig.borrarTokenTemporal();
    dio.close(force: true);
    await servidor.close(force: true);
  });

  test('Obtiene el rol real y conserva el token solo en memoria', () async {
    final usuario = await repositorio.iniciar(
      email: ' USUARIO@EXAMPLE.INVALID ',
      password: 'solo-pruebas',
    );
    expect(usuario.esAdmin, isTrue);
    expect(usuario.id, '7');
    expect(metodo, 'POST');
    expect(ruta, '/auth/login');
    expect(cuerpo['email'], 'usuario@example.invalid');
    expect(ApiConfig.tokenTemporal, 'respuesta-ficticia');
  });

  test('No conserva el token si el inicio de sesion falla', () async {
    ApiConfig.guardarTokenTemporal('valor-sintetico-anterior');
    estado = 401;
    respuesta = {'message': 'Credenciales incorrectas'};
    await expectLater(
      repositorio.iniciar(
        email: 'usuario@example.invalid',
        password: 'solo-pruebas',
      ),
      throwsA(isA<AppException>().having((e) => e.codigo, 'codigo', 401)),
    );
    expect(ApiConfig.tokenTemporal, isNull);
  });

  test('Rechaza un rol desconocido sin almacenar el token', () async {
    (respuesta['usuario'] as Map<String, dynamic>)['rol'] = 'DESCONOCIDO';
    await expectLater(
      repositorio.iniciar(
        email: 'usuario@example.invalid',
        password: 'solo-pruebas',
      ),
      throwsA(isA<AppException>()),
    );
    expect(ApiConfig.tokenTemporal, isNull);
  });
}
