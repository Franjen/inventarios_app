import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:inventarios_app/app.dart';
import 'package:inventarios_app/data/mock/mock_data.dart';
import 'package:inventarios_app/ui/pages/pages.dart';

void main() {
  // Inicia una sesión simulada sin utilizar contraseñas.
  Future<GoRouter> iniciarComoBodeguero(WidgetTester tester) async {
    await tester.pumpWidget(const InventariosApp());

    await tester.pumpAndSettle();

    final login = tester.widget<LoginPage>(find.byType(LoginPage));

    final router = GoRouter.of(tester.element(find.byType(LoginPage)));

    final bodeguero = MockData.usuarios.firstWhere(
      (usuario) => usuario.esBodeguero,
    );

    // Simula el resultado de una autenticación exitosa.
    login.onLogin(bodeguero);

    await tester.pumpAndSettle();

    expect(find.byType(ProductosPage), findsOneWidget);

    return router;
  }

  group('Permisos de navegacion del BODEGUERO', () {
    testWidgets('1. Impide acceder a la creacion de productos', (tester) async {
      final router = await iniciarComoBodeguero(tester);

      router.go('/productos/nuevo');

      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/productos');

      expect(find.byType(ProductoFormPage), findsNothing);
    });

    testWidgets('2. Impide acceder a la edicion de productos', (tester) async {
      final router = await iniciarComoBodeguero(tester);

      router.go('/productos/p1/editar');

      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/productos');

      expect(find.byType(ProductoFormPage), findsNothing);
    });

    testWidgets('3. Impide acceder a la creacion de categorias', (
      tester,
    ) async {
      final router = await iniciarComoBodeguero(tester);

      router.go('/categorias/nueva');

      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/categorias');

      expect(find.byType(CategoriaFormPage), findsNothing);
    });

    testWidgets('4. Impide acceder a la edicion de categorias', (tester) async {
      final router = await iniciarComoBodeguero(tester);

      router.go('/categorias/c1/editar');

      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/categorias');

      expect(find.byType(CategoriaFormPage), findsNothing);
    });

    testWidgets('5. Permite acceder al registro de movimientos', (
      tester,
    ) async {
      final router = await iniciarComoBodeguero(tester);

      router.go('/movimientos/nuevo');

      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        '/movimientos/nuevo',
      );

      expect(find.byType(MovimientoFormPage), findsOneWidget);
    });
  });
}
