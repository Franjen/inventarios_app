import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:inventarios_app/app.dart';
import 'package:inventarios_app/core/router/app_router.dart';
import 'package:inventarios_app/core/security/security.dart';
import 'package:inventarios_app/core/theme/theme.dart';
import 'package:inventarios_app/data/mock/inventario_store.dart';
import 'package:inventarios_app/data/mock/mock_data.dart';
import 'package:inventarios_app/data/models/models.dart';
import 'package:inventarios_app/data/repositories/repositories.dart';
import 'package:inventarios_app/state/state.dart';
import 'package:inventarios_app/ui/pages/pages.dart';

const _bodeguero = Usuario(
  id: '99',
  nombre: 'Bodeguero de prueba',
  email: 'prueba@example.invalid',
  rol: RolUsuario.bodeguero,
);

/// Emula el contrato real sin usar credenciales ni conexión de producción.
class _AuthFalso implements AuthRepository {
  int registros = 0;
  int perfiles = 0;

  @override
  Future<SesionAutenticada> iniciar({
    required String email,
    required String password,
  }) async =>
      const SesionAutenticada(usuario: _bodeguero, token: 'token-ficticio');

  @override
  Future<Usuario> registrar({
    required String nombre,
    required String email,
    required String password,
  }) async {
    registros++;
    return _bodeguero;
  }

  @override
  Future<Usuario> perfil() async {
    perfiles++;
    return _bodeguero;
  }
}

/// Construye el router real con servicios locales y un proveedor de sesión inyectado.
Future<GoRouter> _montar(WidgetTester tester, SesionProvider sesion) async {
  final store = InventarioStore();
  final red = SimulatedNetwork(latencia: Duration.zero);
  final categorias = CategoriasProvider(CategoriasMockRepository(store, red));
  final productos = ProductosProvider(ProductosMockRepository(store, red));
  final router = AppRouter.crear(sesion);
  addTearDown(router.dispose);
  addTearDown(categorias.dispose);
  addTearDown(productos.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: sesion),
        ChangeNotifierProvider.value(value: categorias),
        ChangeNotifierProvider.value(value: productos),
      ],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  unawaited(categorias.cargar());
  unawaited(productos.cargar());
  await tester.pump();
  await tester.pumpAndSettle();
  return router;
}

void main() {
  testWidgets(
    'Login del usuario real abre el inventario y protege el rol BODEGUERO',
    (tester) async {
      final almacen = AlmacenSesionMemoria();
      final sesion = SesionProvider(almacen, TokenSesion(), _AuthFalso());
      addTearDown(sesion.dispose);
      await sesion.restaurar();
      final router = await _montar(tester, sesion);
      await tester.enterText(
        find.byType(TextField).at(0),
        'prueba@example.invalid',
      );
      await tester.enterText(find.byType(TextField).at(1), 'solo-prueba-local');
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();
      expect(find.byType(ProductosPage), findsOneWidget);
      expect(await almacen.leer(), 'token-ficticio');
      router.go('/productos/nuevo');
      await tester.pumpAndSettle();
      expect(find.byType(ProductoFormPage), findsNothing);
      expect(router.routeInformationProvider.value.uri.path, '/productos');
      router.go('/perfil');
      await tester.pumpAndSettle();
      expect(find.text('BODEGUERO'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('Registro real crea BODEGUERO y vuelve al login sin token', (
    tester,
  ) async {
    final repo = _AuthFalso();
    final almacen = AlmacenSesionMemoria();
    final sesion = SesionProvider(almacen, TokenSesion(), repo);
    addTearDown(sesion.dispose);
    await sesion.restaurar();
    await _montar(tester, sesion);
    await tester.tap(find.text('Crear cuenta'));
    await tester.pumpAndSettle();
    expect(find.byType(RegistroPage), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'Usuario de prueba');
    await tester.enterText(
      find.byType(TextField).at(1),
      'prueba@example.invalid',
    );
    await tester.enterText(find.byType(TextField).at(2), 'solo-prueba-local');
    await tester.tap(find.text('Registrarme'));
    await tester.pumpAndSettle();
    expect(repo.registros, 1);
    expect(find.byType(LoginPage), findsOneWidget);
    expect(await almacen.leer(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Una sesión recuperada abre productos y un 401 retorna a login', (
    tester,
  ) async {
    final repo = _AuthFalso();
    final almacen = AlmacenSesionMemoria();
    final token = TokenSesion();
    await almacen.guardar('token-ficticio');
    final sesion = SesionProvider(almacen, token, repo);
    addTearDown(sesion.dispose);
    await sesion.restaurar();
    await _montar(tester, sesion);
    expect(repo.perfiles, 1);
    expect(find.byType(ProductosPage), findsOneWidget);
    token.notificarExpiracion('token-ficticio');
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    expect(await almacen.leer(), isNull);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Cerrar y cambiar identidad recrea el estado de productos', (
    tester,
  ) async {
    await tester.pumpWidget(const InventariosApp());
    await tester.pumpAndSettle();
    final admin = MockData.usuarios.firstWhere((u) => u.esAdmin);
    tester.widget<LoginPage>(find.byType(LoginPage)).onLogin(admin);
    await tester.pumpAndSettle();
    final pagina = find.byType(ProductosPage);
    final anterior = tester.element(pagina).read<ProductosProvider>();
    final router = GoRouter.of(tester.element(pagina));
    router.go('/perfil');
    await tester.pumpAndSettle();
    tester.widget<PerfilPage>(find.byType(PerfilPage)).onCerrarSesion();
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    router.go('/productos');
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    tester
        .widget<LoginPage>(find.byType(LoginPage))
        .onLogin(MockData.usuarios.firstWhere((u) => u.esBodeguero));
    await tester.pumpAndSettle();
    final nuevo = tester.element(pagina).read<ProductosProvider>();
    expect(identical(anterior, nuevo), isFalse);
    expect(nuevo.busqueda, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
