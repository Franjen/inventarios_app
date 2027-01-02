import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:inventarios_app/app.dart';
import 'package:inventarios_app/data/mock/mock_data.dart';
import 'package:inventarios_app/data/models/models.dart';
import 'package:inventarios_app/state/state.dart';
import 'package:inventarios_app/ui/organisms/organisms.dart';
import 'package:inventarios_app/ui/pages/pages.dart';

void main() {
  // Avanza el reloj simulado para terminar las operaciones asíncronas del mock.
  Future<void> esperar(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 600));
    }
    await tester.pumpAndSettle();
  }

  // Inicia sesión mediante el callback del prototipo sin utilizar credenciales.
  Future<ProductosProvider> iniciar(WidgetTester tester) async {
    await tester.pumpWidget(const InventariosApp());
    await tester.pumpAndSettle();
    final login = tester.widget<LoginPage>(find.byType(LoginPage));
    login.onLogin(MockData.usuarios.firstWhere((usuario) => usuario.esAdmin));
    await esperar(tester);
    final pagina = find.byType(ProductosPage);
    expect(pagina, findsOneWidget);
    final provider = tester.element(pagina).read<ProductosProvider>();
    expect(provider.productos, isNotEmpty);
    return provider;
  }

  // Confirma el diálogo real; el formulario permanece debajo hasta guardar.
  Future<void> confirmar(WidgetTester tester, String accion) async {
    await tester.pumpAndSettle();
    final dialogo = find.byType(ConfirmDialog);
    expect(dialogo, findsOneWidget);
    await tester.tap(
      find.descendant(
        of: dialogo,
        matching: find.widgetWithText(TextButton, accion),
      ),
    );
    await esperar(tester);
    expect(tester.takeException(), isNull);
  }

  Future<void> abrirDetalle(WidgetTester tester, Producto producto) async {
    tester
        .widget<ProductosPage>(find.byType(ProductosPage))
        .onDetalle(producto);
    await esperar(tester);
    expect(find.byType(ProductoDetallePage), findsOneWidget);
  }

  testWidgets(
    'Editar vuelve al detalle y después permite regresar al listado sin GlobalKey duplicada',
    (tester) async {
      final provider = await iniciar(tester);
      final original = provider.productos.first;
      await abrirDetalle(tester, original);
      await tester.tap(find.byTooltip('Editar producto'));
      await tester.pumpAndSettle();
      final formulario = tester.widget<ProductoFormPage>(
        find.byType(ProductoFormPage),
      );
      formulario.onGuardar(
        formulario.producto!.copyWith(precio: 44.99, stockMinimo: 4),
      );
      await confirmar(tester, 'Guardar');
      expect(find.byType(ProductoFormPage), findsNothing);
      final detalle = tester.widget<ProductoDetallePage>(
        find.byType(ProductoDetallePage),
      );
      expect(detalle.producto.precio, 44.99);
      expect(detalle.producto.stockMinimo, 4);
      expect(detalle.producto.stock, original.stock);
      detalle.onRegresar();
      await esperar(tester);
      expect(find.byType(ProductosPage), findsOneWidget);
      expect(find.byType(ProductoDetallePage), findsNothing);
      // Comprueba que la navegación inferior sigue disponible tras regresar.
      await tester.tap(find.text('Categorías'));
      await esperar(tester);
      expect(find.byType(CategoriasPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Crear y eliminar conservan el navegador del listado', (
    tester,
  ) async {
    final provider = await iniciar(tester);
    tester.widget<ProductosPage>(find.byType(ProductosPage)).onCrear();
    await tester.pumpAndSettle();
    final formulario = tester.widget<ProductoFormPage>(
      find.byType(ProductoFormPage),
    );
    formulario.onGuardar(
      Producto(
        id: '',
        codigo: 'TEST-NAV-01',
        nombre: 'Adaptador de prueba de navegación',
        precio: 10,
        stock: 0,
        stockMinimo: 2,
        categoriaId: MockData.categorias.first.id,
      ),
    );
    await confirmar(tester, 'Guardar');
    expect(find.byType(ProductosPage), findsOneWidget);
    expect(find.byType(ProductoFormPage), findsNothing);
    final nuevo = provider.productos.singleWhere(
      (p) => p.codigo == 'TEST-NAV-01',
    );
    await abrirDetalle(tester, nuevo);
    await tester.tap(find.byTooltip('Eliminar producto'));
    await confirmar(tester, 'Eliminar');
    expect(find.byType(ProductosPage), findsOneWidget);
    expect(find.byType(ProductoDetallePage), findsNothing);
    expect(provider.productos.any((p) => p.id == nuevo.id), isFalse);
    expect(tester.takeException(), isNull);
  });
}
