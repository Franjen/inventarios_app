import 'dart:async';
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
  late ProductosApiRepository repositorio;

  late int estado;
  late Object? respuesta;
  late String metodo;
  late Uri uri;
  late Object? cuerpo;
  late String? autorizacion;
  late int solicitudes;
  late Object? Function(HttpRequest)? respuestaDinamica;
  late Future<void> Function(HttpRequest)? antesDeResponder;

  const productoJson = <String, dynamic>{
    'id': 5,
    'sku': 'LAP-001',
    'nombre': 'Laptop Lenovo V15',
    'descripcion': 'Equipo tecnológico',
    'marca': 'Lenovo',
    'activo': true,
    'precio': '450.50',
    'stock': 12,
    'stockMinimo': 5,
    'categoriaId': 1,
    'categoria': {'id': 1, 'nombre': 'Computadoras'},
  };

  const productoSolicitud = Producto(
    id: '5',
    codigo: ' lap-001 ',
    nombre: ' Laptop Lenovo V15 ',
    precio: 450.50,
    stock: 999,
    stockMinimo: 5,
    categoriaId: '1',
    marca: 'Lenovo',
    activo: false,
  );

  Map<String, dynamic> pagina({
    int numero = 1,
    int limite = 10,
    int total = 1,
    List<Map<String, dynamic>> datos = const [productoJson],
  }) => {
    'data': datos,
    'meta': {
      'total': total,
      'page': numero,
      'limit': limite,
      'totalPages': (total / limite).ceil(),
    },
  };

  // Servidor HTTP local: comprueba solicitudes reales sin producción ni secretos.
  setUp(() async {
    estado = 200;
    respuesta = productoJson;
    solicitudes = 0;
    respuestaDinamica = null;
    antesDeResponder = null;
    servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    servidor.listen((solicitud) async {
      solicitudes++;
      metodo = solicitud.method;
      uri = solicitud.uri;
      autorizacion = solicitud.headers.value(HttpHeaders.authorizationHeader);
      final texto = await utf8.decoder.bind(solicitud).join();
      cuerpo = texto.isEmpty ? null : jsonDecode(texto);
      solicitud.response.statusCode = estado;
      solicitud.response.headers.contentType = ContentType.json;
      if (antesDeResponder != null) await antesDeResponder!(solicitud);
      final datos = respuestaDinamica == null
          ? respuesta
          : respuestaDinamica!(solicitud);
      solicitud.response.write(jsonEncode(datos));
      await solicitud.response.close();
    });
    cliente = ApiClient.crear(
      urlBase: 'http://127.0.0.1:${servidor.port}',
      // Texto sintético para verificar el interceptor.
      obtenerToken: () => 'prueba-local',
    );
    repositorio = ProductosApiRepository(cliente);
  });

  tearDown(() async {
    cliente.close(force: true);
    await servidor.close(force: true);
  });

  Matcher errorCodigo(int codigo) =>
      isA<AppException>().having((e) => e.codigo, 'código', codigo);

  group('Modelo y repositorio REST de productos', () {
    test(
      '1. Convierte SKU, Decimal, categoría e identificadores de Prisma',
      () {
        final producto = Producto.fromJson(productoJson);
        expect(producto.id, '5');
        expect(producto.codigo, 'LAP-001');
        expect(producto.precio, 450.50);
        expect(producto.categoriaId, '1');
        expect(producto.categoriaNombre, 'Computadoras');
        expect(producto.marca, 'Lenovo');
        expect(producto.stock, 12);
        expect(producto.estado, EstadoProducto.disponible);
      },
    );

    test('2. Admite un precio JSON numérico y determina stock bajo', () {
      final producto = Producto.fromJson({
        ...productoJson,
        'precio': 29.99,
        'stock': 3,
      });
      expect(producto.precio, 29.99);
      expect(producto.estado, EstadoProducto.stockBajo);
    });

    test('3. Rechaza un precio inválido recibido del servidor', () {
      expect(
        () => Producto.fromJson({...productoJson, 'precio': 'incorrecto'}),
        throwsA(isA<AppException>()),
      );
    });

    test('4. Envía búsqueda y categoría por ID y lee los metadatos', () async {
      respuesta = pagina(numero: 2, limite: 2, total: 5);
      final resultado = await repositorio.listarPagina(
        pagina: 2,
        limite: 2,
        busqueda: ' Lenovo ',
        categoriaId: '1',
      );
      expect(metodo, 'GET');
      expect(uri.path, '/productos');
      expect(uri.queryParameters, {
        'page': '2',
        'limit': '2',
        'search': 'Lenovo',
        'categoriaId': '1',
      });
      expect(autorizacion, 'Bearer prueba-local');
      expect(resultado.total, 5);
      expect(resultado.totalPaginas, 3);
      expect(resultado.productos.single.codigo, 'LAP-001');
    });

    test('5. Lee una búsqueda vacía con cero páginas', () async {
      respuesta = pagina(total: 0, datos: []);
      final resultado = await repositorio.listarPagina();
      expect(resultado.productos, isEmpty);
      expect(resultado.totalPaginas, 0);
      expect(uri.queryParameters.containsKey('search'), isFalse);
    });

    test('6. Consulta el detalle real por ID numérico', () async {
      final producto = await repositorio.obtener('5');
      expect(producto.nombre, 'Laptop Lenovo V15');
      expect(uri.path, '/productos/5');
      expect(metodo, 'GET');
    });

    test('7. Crea con DTO autorizado sin enviar ID ni stock', () async {
      estado = 201;
      respuesta = {...productoJson, 'stock': 0};
      final creado = await repositorio.crear(productoSolicitud);
      expect(creado.stock, 0);
      expect(metodo, 'POST');
      expect(uri.path, '/productos');
      expect(cuerpo, {
        'sku': 'LAP-001',
        'nombre': 'Laptop Lenovo V15',
        'descripcion': null,
        'precio': 450.50,
        'stockMinimo': 5,
        'categoriaId': 1,
        'marca': 'Lenovo',
        'activo': false,
      });
    });

    test(
      '8. Actualiza sin enviar stock, marca ni activo no editables',
      () async {
        final actualizado = await repositorio.actualizar(productoSolicitud);
        expect(metodo, 'PATCH');
        expect(uri.path, '/productos/5');
        expect(cuerpo, {
          'sku': 'LAP-001',
          'nombre': 'Laptop Lenovo V15',
          'descripcion': null,
          'precio': 450.50,
          'stockMinimo': 5,
          'categoriaId': 1,
        });
        expect(actualizado.stock, 12);
      },
    );

    test('9. Elimina por ID sin enviar cuerpo', () async {
      await repositorio.eliminar('5');
      expect(metodo, 'DELETE');
      expect(uri.path, '/productos/5');
      expect(cuerpo, isNull);
    });

    test('10. Traduce conflicto 409 de SKU o categoría', () async {
      estado = 409;
      respuesta = {'message': 'Conflicto'};
      await expectLater(
        repositorio.crear(productoSolicitud),
        throwsA(errorCodigo(409)),
      );
    });

    test('11. Explica conflicto de producto con movimientos', () async {
      estado = 409;
      respuesta = {'message': 'Conflicto'};
      await expectLater(
        repositorio.eliminar('5'),
        throwsA(
          isA<AppException>().having(
            (e) => e.mensaje,
            'mensaje',
            contains('movimientos'),
          ),
        ),
      );
    });

    test('12. Maneja HTTP 401 de sesión no válida', () async {
      estado = 401;
      await expectLater(repositorio.listarPagina(), throwsA(errorCodigo(401)));
    });

    test('13. Maneja HTTP 403 de permisos insuficientes', () async {
      estado = 403;
      await expectLater(
        repositorio.crear(productoSolicitud),
        throwsA(errorCodigo(403)),
      );
    });

    test('14. Maneja HTTP 404 al consultar un producto', () async {
      estado = 404;
      await expectLater(repositorio.obtener('5'), throwsA(errorCodigo(404)));
    });

    test('15. Rechaza metadatos incompletos o inconsistentes', () async {
      respuesta = {
        'data': [productoJson],
        'meta': {'total': 1},
      };
      await expectLater(
        repositorio.listarPagina(),
        throwsA(isA<AppException>()),
      );
    });

    test(
      '16. Valida identificadores y paginación antes de realizar HTTP',
      () async {
        await expectLater(repositorio.obtener('p1'), throwsA(errorCodigo(400)));
        await expectLater(
          repositorio.listarPagina(pagina: 0),
          throwsA(errorCodigo(400)),
        );
        await expectLater(
          repositorio.listarPagina(categoriaId: 'c1'),
          throwsA(errorCodigo(400)),
        );
        expect(solicitudes, 0);
      },
    );
  });

  group('Provider con repositorio HTTP local', () {
    test(
      '17. Avanza de página y conserva la información del servidor',
      () async {
        final provider = ProductosProvider(repositorio, limite: 2);
        addTearDown(provider.dispose);
        respuesta = pagina(limite: 2, total: 5);
        expect(await provider.cargar(), isTrue);
        expect(provider.totalPaginas, 3);

        respuesta = pagina(
          numero: 2,
          limite: 2,
          total: 5,
          datos: [
            {...productoJson, 'id': 6, 'sku': 'MON-001'},
          ],
        );
        expect(await provider.irPagina(2), isTrue);
        expect(provider.pagina, 2);
        expect(provider.productos.single.id, '6');
        expect(provider.buscarPorId('5'), isNotNull);
      },
    );

    test('18. Reinicia la página al cambiar búsqueda y categoría', () async {
      final provider = ProductosProvider(repositorio, limite: 2);
      addTearDown(provider.dispose);
      respuesta = pagina(limite: 2, total: 5);
      await provider.cargar();
      respuesta = pagina(numero: 2, limite: 2, total: 5);
      await provider.irPagina(2);

      respuesta = pagina(limite: 2);
      expect(
        await provider.filtrar(busqueda: 'Lenovo', categoriaId: '1'),
        isTrue,
      );
      expect(provider.pagina, 1);
      expect(uri.queryParameters['search'], 'Lenovo');
      expect(uri.queryParameters['categoriaId'], '1');
      expect(provider.total, 1);
    });

    test(
      '19. Recupera el estado después de una respuesta HTTP errónea',
      () async {
        final provider = ProductosProvider(repositorio);
        addTearDown(provider.dispose);
        estado = 503;
        expect(await provider.cargar(), isFalse);
        expect(provider.tieneError, isTrue);

        estado = 200;
        respuesta = pagina();
        expect(await provider.cargar(), isTrue);
        expect(provider.exitoso, isTrue);
        expect(provider.productos.single.id, '5');
      },
    );

    test(
      '20. Actualiza la caché de detalle desde GET productos por ID',
      () async {
        final provider = ProductosProvider(repositorio);
        addTearDown(provider.dispose);
        respuesta = pagina();
        await provider.cargar();

        respuesta = {...productoJson, 'stock': 2};
        final detalle = await provider.consultarDetalle('5');
        expect(detalle?.stock, 2);
        expect(provider.buscarPorId('5')?.stock, 2);
        expect(provider.productos.single.estado, EstadoProducto.stockBajo);
      },
    );

    test('21. Impide doble envío y recarga después de crear', () async {
      final provider = ProductosProvider(repositorio);
      addTearDown(provider.dispose);
      respuestaDinamica = (solicitud) => solicitud.method == 'POST'
          ? {...productoJson, 'stock': 0}
          : pagina(
              datos: [
                {...productoJson, 'stock': 0},
              ],
            );

      final primero = provider.crear(productoSolicitud);
      final segundo = provider.crear(productoSolicitud);
      expect(await segundo, isFalse);
      expect(await primero, isTrue);
      expect(solicitudes, 2); // POST y GET; nunca dos POST.
      expect(provider.productos.single.stock, 0);
      expect(provider.exitoso, isTrue);
    });

    test(
      '22. Regresa a la última página si se elimina su último producto',
      () async {
        final provider = ProductosProvider(repositorio, limite: 2);
        addTearDown(provider.dispose);
        var eliminado = false;
        respuestaDinamica = (solicitud) {
          if (solicitud.method == 'DELETE') {
            eliminado = true;
            return productoJson;
          }
          final numero = int.parse(solicitud.uri.queryParameters['page']!);
          return pagina(
            numero: numero,
            limite: 2,
            total: eliminado ? 2 : 3,
            datos: numero == 1
                ? [
                    {...productoJson, 'id': 1, 'sku': 'LAP-002'},
                    {...productoJson, 'id': 2, 'sku': 'PER-001'},
                  ]
                : eliminado
                ? []
                : [productoJson],
          );
        };
        await provider.cargar();
        await provider.irPagina(2);
        expect(provider.pagina, 2);
        expect(await provider.eliminar('5'), isTrue);
        expect(provider.pagina, 1);
        expect(provider.totalPaginas, 1);
        expect(provider.total, 2);
        expect(provider.buscarPorId('5'), isNull);
      },
    );

    test(
      '23. No pierde una búsqueda ingresada durante otra solicitud',
      () async {
        final provider = ProductosProvider(repositorio);
        addTearDown(provider.dispose);
        final iniciada = Completer<void>();
        final continuar = Completer<void>();
        antesDeResponder = (solicitud) async {
          if (solicitud.uri.queryParameters['search'] == 'Lenovo') {
            iniciada.complete();
            await continuar.future;
          }
        };
        respuestaDinamica = (solicitud) => pagina(
          datos: [
            if (solicitud.uri.queryParameters['search'] == 'Monitor')
              {...productoJson, 'id': 6, 'sku': 'MON-001', 'nombre': 'Monitor'}
            else
              productoJson,
          ],
        );
        final primera = provider.filtrar(busqueda: 'Lenovo');
        await iniciada.future;
        await provider.filtrar(busqueda: 'Monitor');
        continuar.complete();
        expect(await primera, isTrue);
        expect(provider.productos.single.nombre, 'Monitor');
        expect(provider.busqueda, 'Monitor');
      },
    );
  });
}
