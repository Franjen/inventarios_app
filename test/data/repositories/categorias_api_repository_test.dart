import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:inventarios_app/core/errors/app_exception.dart';
import 'package:inventarios_app/core/network/network.dart';
import 'package:inventarios_app/data/models/models.dart';
import 'package:inventarios_app/data/repositories/repositories.dart';
import 'package:inventarios_app/state/state.dart';

void main() {
  late HttpServer servidor;
  late Dio cliente;
  late CategoriasApiRepository repositorio;

  late int estado;
  late Object? respuesta;
  late String metodo;
  late String ruta;
  late String? autorizacion;
  late Object? cuerpo;

  var servidorCerrado = false;

  const categoriaJson = {
    'id': 1,
    'nombre': 'Computadoras',
    'descripcion': 'Equipos tecnológicos',
  };

  // Prepara un servidor independiente para cada prueba.
  setUp(() async {
    estado = 200;
    respuesta = categoriaJson;
    servidorCerrado = false;

    servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);

    servidor.listen((solicitud) async {
      metodo = solicitud.method;
      ruta = solicitud.uri.path;

      autorizacion = solicitud.headers.value(HttpHeaders.authorizationHeader);

      final texto = await utf8.decoder.bind(solicitud).join();

      cuerpo = texto.isEmpty ? null : jsonDecode(texto);

      solicitud.response.statusCode = estado;
      solicitud.response.headers.contentType = ContentType.json;

      solicitud.response.write(jsonEncode(respuesta));
      await solicitud.response.close();
    });

    cliente = ApiClient.crear(
      urlBase: 'http://127.0.0.1:${servidor.port}',
      // Valor sintético para probar el encabezado, no es una credencial real.
      obtenerToken: () => 'prueba-local',
    );

    repositorio = CategoriasApiRepository(cliente);
  });

  // Libera los recursos después de cada prueba.
  tearDown(() async {
    cliente.close(force: true);

    if (!servidorCerrado) {
      await servidor.close(force: true);
    }
  });

  group('Repositorio REST de categorias', () {
    test('1. Lista categorias y envia el encabezado Bearer', () async {
      respuesta = [categoriaJson];

      final categorias = await repositorio.listar();

      expect(categorias.length, 1);
      expect(categorias.first.id, '1');
      expect(categorias.first.nombre, 'Computadoras');
      expect(metodo, 'GET');
      expect(ruta, '/categorias');
      expect(autorizacion, 'Bearer prueba-local');
    });

    test('2. Consulta una categoria por identificador', () async {
      final categoria = await repositorio.obtener('1');

      expect(categoria.nombre, 'Computadoras');
      expect(ruta, '/categorias/1');
      expect(metodo, 'GET');
    });

    test('3. Crea una categoria sin enviar un ID temporal', () async {
      estado = 201;

      await repositorio.crear(
        const Categoria(
          id: 'temporal',
          nombre: ' Computadoras ',
          descripcion: 'Equipos tecnológicos',
        ),
      );

      expect(metodo, 'POST');
      expect(ruta, '/categorias');
      expect(cuerpo, {
        'nombre': 'Computadoras',
        'descripcion': 'Equipos tecnológicos',
      });
    });

    test('4. Actualiza una categoria mediante PATCH', () async {
      await repositorio.actualizar(
        const Categoria(id: '1', nombre: 'Computadoras'),
      );

      expect(metodo, 'PATCH');
      expect(ruta, '/categorias/1');
      expect(cuerpo, {'nombre': 'Computadoras', 'descripcion': ''});
    });

    test('5. Elimina una categoria mediante DELETE', () async {
      await repositorio.eliminar('1');

      expect(metodo, 'DELETE');
      expect(ruta, '/categorias/1');
    });

    test('6. Traduce el error de categoria duplicada', () async {
      estado = 409;
      respuesta = {'message': 'Registro duplicado'};

      await expectLater(
        repositorio.crear(const Categoria(id: '', nombre: 'Computadoras')),
        throwsA(
          isA<AppException>()
              .having((e) => e.codigo, 'codigo', 409)
              .having((e) => e.mensaje, 'mensaje', contains('Ya existe')),
        ),
      );
    });

    test('7. Protege categorias con productos asociados', () async {
      estado = 409;
      respuesta = {'message': 'Existen registros relacionados'};

      await expectLater(
        repositorio.eliminar('1'),
        throwsA(
          isA<AppException>()
              .having((e) => e.codigo, 'codigo', 409)
              .having(
                (e) => e.mensaje,
                'mensaje',
                contains('productos asociados'),
              ),
        ),
      );
    });

    test('8. Traduce una autenticacion invalida', () async {
      estado = 401;

      await expectLater(
        repositorio.listar(),
        throwsA(isA<AppException>().having((e) => e.codigo, 'codigo', 401)),
      );
    });

    test('9. Rechaza operaciones sin permisos', () async {
      estado = 403;

      await expectLater(
        repositorio.eliminar('1'),
        throwsA(isA<AppException>().having((e) => e.codigo, 'codigo', 403)),
      );
    });

    test('10. Rechaza una respuesta con formato incorrecto', () async {
      respuesta = {'resultado': 'incorrecto'};

      await expectLater(repositorio.listar(), throwsA(isA<AppException>()));
    });

    test('11. Controla una conexion no disponible', () async {
      await servidor.close(force: true);
      servidorCerrado = true;

      await expectLater(repositorio.listar(), throwsA(isA<AppException>()));
    });
  });

  group('CategoriasProvider con repositorio REST', () {
    test('12. Notifica carga y exito con datos reales HTTP', () async {
      respuesta = [categoriaJson];

      final provider = CategoriasProvider(repositorio);
      addTearDown(provider.dispose);

      final estados = <EstadoCarga>[];

      provider.addListener(() {
        estados.add(provider.estado);
      });

      expect(await provider.cargar(), isTrue);
      expect(provider.categorias.length, 1);
      expect(estados, [EstadoCarga.cargando, EstadoCarga.exitoso]);
    });

    test('13. Conserva los datos cuando ocurre un error', () async {
      respuesta = [categoriaJson];

      final provider = CategoriasProvider(repositorio);
      addTearDown(provider.dispose);

      expect(await provider.cargar(), isTrue);

      estado = 503;

      expect(await provider.cargar(), isFalse);
      expect(provider.tieneError, isTrue);
      expect(provider.categorias.length, 1);

      estado = 200;

      expect(await provider.cargar(), isTrue);
      expect(provider.tieneError, isFalse);
    });

    test('14. Impide realizar dos envios simultaneos', () async {
      estado = 201;

      final provider = CategoriasProvider(repositorio);
      addTearDown(provider.dispose);

      const categoria = Categoria(id: '', nombre: 'Computadoras');

      final primera = provider.crear(categoria);
      final segunda = await provider.crear(categoria);

      expect(segunda, isFalse);
      expect(await primera, isTrue);
      expect(provider.categorias.length, 1);
    });
  });
}
