import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:inventarios_app/core/theme/theme.dart';
import 'package:inventarios_app/data/mock/inventario_store.dart';
import 'package:inventarios_app/data/mock/mock_data.dart';
import 'package:inventarios_app/data/repositories/repositories.dart';
import 'package:inventarios_app/state/state.dart';
import 'package:inventarios_app/ui/molecules/molecules.dart';
import 'package:inventarios_app/ui/pages/pages.dart';

void main() {
  testWidgets('La X limpia el campo y comunica la acción', (tester) async {
    final controlador = TextEditingController(text: 'Logitech');
    var llamadas = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchField(controller: controlador, onClear: () => llamadas++),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Limpiar búsqueda'));
    await tester.pumpAndSettle();
    expect(controlador.text, isEmpty);
    expect(llamadas, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    controlador.dispose();
  });

  testWidgets('Los filtros se pueden arrastrar con el mouse', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 250,
              child: FilterChipsRow(
                options: const [
                  'Todos',
                  'Almacenamiento',
                  'Computadoras',
                  'Monitores',
                  'Periféricos',
                ],
                selected: 'Todos',
                onSelected: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    final desplazable = find.descendant(
      of: find.byType(FilterChipsRow),
      matching: find.byType(Scrollable),
    );
    final posicion = tester.state<ScrollableState>(desplazable).position;
    expect(posicion.maxScrollExtent, greaterThan(0));
    await tester.drag(
      desplazable,
      const Offset(-180, 0),
      kind: ui.PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(posicion.pixels, greaterThan(0));
  });

  testWidgets(
    'Buscar y limpiar restaura el listado sin ocultar las tarjetas durante la petición',
    (tester) async {
      final store = InventarioStore();
      final red = SimulatedNetwork(latencia: const Duration(milliseconds: 200));
      final categorias = CategoriasProvider(
        CategoriasMockRepository(store, red),
      );
      final productos = ProductosProvider(ProductosMockRepository(store, red));
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: categorias),
            ChangeNotifierProvider.value(value: productos),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            home: ProductosPage(
              usuario: MockData.usuarios.firstWhere(
                (usuario) => usuario.esAdmin,
              ),
              onDetalle: (_) {},
              onCrear: () {},
            ),
          ),
        ),
      );
      // Inicia la carga fuera de build y usa una latencia controlada.
      unawaited(categorias.cargar());
      unawaited(productos.cargar());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(find.text('Laptop Lenovo ThinkPad'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Logitech');
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Laptop Lenovo ThinkPad'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(find.text('Mouse inalámbrico Logitech'), findsOneWidget);
      expect(find.text('Laptop Lenovo ThinkPad'), findsNothing);
      await tester.tap(find.byTooltip('Limpiar búsqueda'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(productos.busqueda, isEmpty);
      expect(find.text('Laptop Lenovo ThinkPad'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      categorias.dispose();
      productos.dispose();
    },
  );
}
