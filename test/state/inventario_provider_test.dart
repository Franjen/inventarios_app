import 'package:flutter_test/flutter_test.dart';

import 'package:inventarios_app/data/models/models.dart';
import 'package:inventarios_app/data/mock/inventario_store.dart';
import 'package:inventarios_app/data/repositories/repositories.dart';
import 'package:inventarios_app/state/carga_notifier.dart';
import 'package:inventarios_app/state/categorias_provider.dart';
import 'package:inventarios_app/state/productos_provider.dart';
import 'package:inventarios_app/state/movimientos_provider.dart';

void main() {
  late InventarioStore store;
  late SimulatedNetwork red;
  late CategoriasProvider categorias;
  late ProductosProvider productos;
  late MovimientosProvider movimientos;

  // Crea un inventario independiente antes de cada prueba.
  setUp(() {
    store = InventarioStore();

    red = SimulatedNetwork(latencia: Duration.zero);

    categorias = CategoriasProvider(CategoriasMockRepository(store, red));

    productos = ProductosProvider(ProductosMockRepository(store, red));

    movimientos = MovimientosProvider(
      MovimientosRepository(store, red),
      productos,
    );
  });

  // Libera los recursos utilizados por los proveedores.
  tearDown(() {
    movimientos.dispose();
    productos.dispose();
    categorias.dispose();
  });

  group('CategoriasProvider', () {
    test('1. Carga correctamente las categorias', () async {
      expect(await categorias.cargar(), isTrue);
      expect(categorias.categorias, isNotEmpty);
      expect(categorias.estado, EstadoCarga.exitoso);
    });

    test('2. Crea una nueva categoria', () async {
      await categorias.cargar();

      final cantidadInicial = categorias.categorias.length;

      final resultado = await categorias.crear(
        const Categoria(
          id: '',
          nombre: 'Accesorios tecnologicos',
          descripcion: 'Accesorios informaticos',
        ),
      );

      expect(resultado, isTrue);
      expect(categorias.categorias.length, cantidadInicial + 1);

      expect(
        categorias.categorias.any(
          (item) => item.nombre == 'Accesorios tecnologicos',
        ),
        isTrue,
      );
    });

    test('3. Actualiza una categoria existente', () async {
      await categorias.cargar();

      final original = categorias.buscarPorId('c1')!;

      final resultado = await categorias.actualizar(
        original.copyWith(nombre: 'Equipos informaticos'),
      );

      expect(resultado, isTrue);
      expect(categorias.buscarPorId('c1')!.nombre, 'Equipos informaticos');
    });

    test('4. Rechaza categorias duplicadas', () async {
      await categorias.cargar();

      final cantidadInicial = categorias.categorias.length;
      final nombreExistente = categorias.categorias.first.nombre;

      final resultado = await categorias.crear(
        Categoria(id: '', nombre: nombreExistente),
      );

      expect(resultado, isFalse);
      expect(categorias.tieneError, isTrue);
      expect(categorias.mensajeError, isNotNull);
      expect(categorias.categorias.length, cantidadInicial);
    });

    test('5. Elimina una categoria sin productos', () async {
      await categorias.cargar();

      await categorias.crear(
        const Categoria(id: '', nombre: 'Categoria temporal'),
      );

      final nueva = categorias.categorias.firstWhere(
        (item) => item.nombre == 'Categoria temporal',
      );

      expect(await categorias.eliminar(nueva.id), isTrue);
      expect(categorias.buscarPorId(nueva.id), isNull);
    });

    test('6. Protege categorias con productos asociados', () async {
      await categorias.cargar();

      expect(await categorias.eliminar('c1'), isFalse);
      expect(categorias.tieneError, isTrue);
      expect(categorias.buscarPorId('c1'), isNotNull);
    });
  });

  group('ProductosProvider', () {
    test('7. Carga correctamente los productos', () async {
      expect(await productos.cargar(), isTrue);
      expect(productos.productos, isNotEmpty);
      expect(productos.estado, EstadoCarga.exitoso);
    });

    test('8. Crea un producto con stock inicial cero', () async {
      await productos.cargar();

      final resultado = await productos.crear(
        const Producto(
          id: '',
          codigo: 'PER-0099',
          nombre: 'Audifonos Logitech H390',
          precio: 29.99,
          stock: 0,
          stockMinimo: 3,
          categoriaId: 'c2',
        ),
      );

      expect(resultado, isTrue);

      final nuevo = productos.productos.firstWhere(
        (item) => item.codigo == 'PER-0099',
      );

      expect(nuevo.stock, 0);
      expect(nuevo.estado, EstadoProducto.agotado);
    });

    test('9. Actualiza un producto sin modificar su stock', () async {
      await productos.cargar();

      final original = productos.buscarPorId('p1')!;

      final resultado = await productos.actualizar(
        original.copyWith(
          nombre: 'Laptop Lenovo actualizada',
          precio: 799.99,
          stock: 999,
        ),
      );

      expect(resultado, isTrue);

      final actualizado = productos.buscarPorId('p1')!;

      expect(actualizado.nombre, 'Laptop Lenovo actualizada');
      expect(actualizado.precio, 799.99);
      expect(actualizado.stock, original.stock);
    });

    test('10. Rechaza codigos de producto duplicados', () async {
      await productos.cargar();

      final cantidadInicial = productos.productos.length;
      final existente = productos.productos.first;

      final resultado = await productos.crear(
        existente.copyWith(id: '', nombre: 'Producto duplicado'),
      );

      expect(resultado, isFalse);
      expect(productos.tieneError, isTrue);
      expect(productos.productos.length, cantidadInicial);
    });

    test('11. Protege productos con movimientos asociados', () async {
      await productos.cargar();

      expect(await productos.eliminar('p1'), isFalse);
      expect(productos.tieneError, isTrue);
      expect(productos.buscarPorId('p1'), isNotNull);
    });
  });

  group('MovimientosProvider', () {
    test('12. Carga el historial de movimientos', () async {
      expect(await movimientos.cargar(), isTrue);
      expect(movimientos.movimientos, isNotEmpty);
      expect(movimientos.estado, EstadoCarga.exitoso);
    });

    test('13. Registra una entrada y aumenta el stock', () async {
      await productos.cargar();
      await movimientos.cargar();

      final stockInicial = productos.buscarPorId('p1')!.stock;
      final historialInicial = movimientos.movimientos.length;

      final resultado = await movimientos.registrar(
        productoId: 'p1',
        tipo: TipoMovimiento.entrada,
        cantidad: 10,
        motivo: 'Compra al proveedor',
      );

      expect(resultado, isTrue);
      expect(productos.buscarPorId('p1')!.stock, stockInicial + 10);

      expect(movimientos.movimientos.length, historialInicial + 1);

      expect(movimientos.movimientos.first.tipo, TipoMovimiento.entrada);
    });

    test('14. Registra una salida y disminuye el stock', () async {
      await productos.cargar();
      await movimientos.cargar();

      final stockInicial = productos.buscarPorId('p1')!.stock;

      final resultado = await movimientos.registrar(
        productoId: 'p1',
        tipo: TipoMovimiento.salida,
        cantidad: 5,
        motivo: 'Venta al cliente',
      );

      expect(resultado, isTrue);
      expect(productos.buscarPorId('p1')!.stock, stockInicial - 5);

      expect(movimientos.movimientos.first.tipo, TipoMovimiento.salida);
    });

    test('15. Rechaza salidas con stock insuficiente', () async {
      await productos.cargar();
      await movimientos.cargar();

      final stockInicial = productos.buscarPorId('p1')!.stock;
      final historialInicial = movimientos.movimientos.length;

      final resultado = await movimientos.registrar(
        productoId: 'p1',
        tipo: TipoMovimiento.salida,
        cantidad: stockInicial + 1,
        motivo: 'Prueba de stock insuficiente',
      );

      expect(resultado, isFalse);
      expect(movimientos.tieneError, isTrue);

      expect(productos.buscarPorId('p1')!.stock, stockInicial);

      expect(movimientos.movimientos.length, historialInicial);
    });

    test('16. Rechaza movimientos con cantidad cero', () async {
      await productos.cargar();
      await movimientos.cargar();

      final stockInicial = productos.buscarPorId('p1')!.stock;
      final historialInicial = movimientos.movimientos.length;

      final resultado = await movimientos.registrar(
        productoId: 'p1',
        tipo: TipoMovimiento.entrada,
        cantidad: 0,
      );

      expect(resultado, isFalse);
      expect(movimientos.tieneError, isTrue);

      expect(productos.buscarPorId('p1')!.stock, stockInicial);

      expect(movimientos.movimientos.length, historialInicial);
    });
  });

  group('Estados de carga y errores', () {
    test('17. Notifica los estados de carga y exito', () async {
      final estados = <EstadoCarga>[];

      categorias.addListener(() {
        estados.add(categorias.estado);
      });

      expect(categorias.estado, EstadoCarga.inicial);

      await categorias.cargar();

      expect(estados, [EstadoCarga.cargando, EstadoCarga.exitoso]);
    });

    test('18. Recupera la conexion despues de un error', () async {
      red.simularError = true;

      expect(await categorias.cargar(), isFalse);
      expect(categorias.estado, EstadoCarga.error);
      expect(categorias.mensajeError, isNotNull);

      red.simularError = false;

      expect(await categorias.cargar(), isTrue);
      expect(categorias.estado, EstadoCarga.exitoso);
      expect(categorias.mensajeError, isNull);
      expect(categorias.categorias, isNotEmpty);
    });
  });
}
