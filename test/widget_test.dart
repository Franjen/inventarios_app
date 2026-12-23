import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:inventarios_app/app.dart';
import 'package:inventarios_app/core/theme/app_theme.dart';
import 'package:inventarios_app/core/theme/app_spacing.dart';
import 'package:inventarios_app/core/theme/app_radii.dart';
import 'package:inventarios_app/data/models/enums.dart';
import 'package:inventarios_app/ui/atoms/app_button.dart';
import 'package:inventarios_app/ui/atoms/app_text_field.dart';
import 'package:inventarios_app/ui/atoms/status_badge.dart';
import 'package:inventarios_app/ui/atoms/app_filter_chip.dart';
import 'package:inventarios_app/ui/molecules/search_field.dart';
import 'package:inventarios_app/ui/molecules/filter_chips_row.dart';
import 'package:inventarios_app/ui/molecules/app_snack_bar.dart';

import 'package:go_router/go_router.dart';
import 'package:inventarios_app/ui/pages/login_page.dart';
import 'package:inventarios_app/ui/pages/registro_page.dart';
import 'package:inventarios_app/ui/pages/galeria_page.dart';

Widget entorno(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  // TAREA 01: FUNDAMENTOS Y TEMA.

  testWidgets('Muestra la galería del inventario', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const GaleriaPage()),
    );

    await tester.pumpAndSettle();

    expect(find.text('Inventario Tecnológico'), findsOneWidget);
    expect(find.text('Galería de componentes'), findsOneWidget);
    expect(find.byType(AppButton), findsWidgets);
  });

  test('Los temas utilizan Material Design 3', () {
    expect(AppTheme.light.useMaterial3, isTrue);
    expect(AppTheme.dark.useMaterial3, isTrue);
  });

  test('Los temas tienen la luminosidad correcta', () {
    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.dark.brightness, Brightness.dark);
  });

  test('El tema utiliza la fuente Roboto', () {
    expect(AppTheme.light.textTheme.bodyMedium?.fontFamily, 'Roboto');
    expect(AppTheme.dark.textTheme.bodyMedium?.fontFamily, 'Roboto');
  });

  test('Los espaciados coinciden con el diseño', () {
    expect(Spacing.xs, 4.0);
    expect(Spacing.sm, 8.0);
    expect(Spacing.md, 12.0);
    expect(Spacing.lg, 16.0);
    expect(Spacing.xl, 24.0);
    expect(Spacing.xxl, 32.0);
    expect(Spacing.xxxl, 48.0);
  });

  test('Los radios coinciden con el diseño', () {
    expect(Radii.none, 0.0);
    expect(Radii.xs, 4.0);
    expect(Radii.sm, 8.0);
    expect(Radii.md, 12.0);
    expect(Radii.lg, 16.0);
    expect(Radii.xl, 28.0);
    expect(Radii.full, 999.0);
  });

  // TAREA 02: ÁTOMOS Y MOLÉCULAS.

  testWidgets('AppButton ejecuta su acción', (tester) async {
    var pulsado = false;

    await tester.pumpWidget(
      entorno(AppButton(label: 'Guardar', onPressed: () => pulsado = true)),
    );

    await tester.tap(find.text('Guardar'));
    expect(pulsado, isTrue);
  });

  testWidgets('AppButton permite deshabilitar acciones', (tester) async {
    await tester.pumpWidget(
      entorno(const AppButton(label: 'Guardar', onPressed: null)),
    );

    final button = tester.widget<FilledButton>(find.byType(FilledButton));

    expect(button.onPressed, isNull);
  });

  testWidgets('AppTextField muestra errores', (tester) async {
    await tester.pumpWidget(
      entorno(const AppTextField(label: 'Código', error: 'Código duplicado')),
    );

    expect(find.text('Código duplicado'), findsOneWidget);
  });

  testWidgets('StatusBadge muestra los estados del inventario', (tester) async {
    await tester.pumpWidget(
      entorno(
        const Wrap(
          children: [
            StatusBadge.producto(EstadoProducto.disponible),
            StatusBadge.producto(EstadoProducto.stockBajo),
            StatusBadge.producto(EstadoProducto.agotado),
            StatusBadge.tipo(TipoMovimiento.entrada),
            StatusBadge.tipo(TipoMovimiento.salida),
          ],
        ),
      ),
    );

    expect(find.text('Disponible'), findsOneWidget);
    expect(find.text('Stock bajo'), findsOneWidget);
    expect(find.text('Agotado'), findsOneWidget);
    expect(find.text('Entrada'), findsOneWidget);
    expect(find.text('Salida'), findsOneWidget);
  });

  testWidgets('AppFilterChip permite seleccionar filtros', (tester) async {
    var seleccionado = false;

    await tester.pumpWidget(
      entorno(
        AppFilterChip(
          label: 'Disponible',
          selected: false,
          onSelected: (value) => seleccionado = value,
        ),
      ),
    );

    await tester.tap(find.text('Disponible'));
    expect(seleccionado, isTrue);
  });

  testWidgets('SearchField recibe el texto de búsqueda', (tester) async {
    var busqueda = '';

    await tester.pumpWidget(
      entorno(SearchField(onChanged: (value) => busqueda = value)),
    );

    await tester.enterText(find.byType(TextField), 'Laptop');

    expect(busqueda, 'Laptop');
  });

  testWidgets('FilterChipsRow comunica el filtro seleccionado', (tester) async {
    var filtro = 'Todos';

    await tester.pumpWidget(
      entorno(
        FilterChipsRow(
          options: const ['Todos', 'Disponible', 'Stock bajo', 'Agotado'],
          selected: filtro,
          onSelected: (value) => filtro = value,
        ),
      ),
    );

    await tester.tap(find.text('Stock bajo'));
    expect(filtro, 'Stock bajo');
  });

  testWidgets('AppSnackBar muestra una notificación', (tester) async {
    await tester.pumpWidget(
      entorno(
        Builder(
          builder: (context) {
            return AppButton(
              label: 'Mostrar mensaje',
              onPressed: () {
                AppSnackBar.show(
                  context,
                  message: 'Producto guardado correctamente',
                  type: AppSnackBarType.success,
                );
              },
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Mostrar mensaje'));
    await tester.pumpAndSettle();

    expect(find.text('Producto guardado correctamente'), findsOneWidget);
  });

  // TAREA 03: PROTOTIPO Y NAVEGACIÓN.

  testWidgets('La aplicación inicia en Login', (tester) async {
    await tester.pumpWidget(const InventariosApp());
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(RegistroPage), findsNothing);
  });

  testWidgets('Permite navegar entre Login y Registro', (tester) async {
    await tester.pumpWidget(const InventariosApp());
    await tester.pumpAndSettle();

    final router = GoRouter.of(tester.element(find.byType(LoginPage)));

    router.go('/registro');
    await tester.pumpAndSettle();

    expect(find.byType(RegistroPage), findsOneWidget);

    router.go('/login');
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('Protege Productos cuando no existe sesión', (tester) async {
    await tester.pumpWidget(const InventariosApp());
    await tester.pumpAndSettle();

    final router = GoRouter.of(tester.element(find.byType(LoginPage)));

    router.go('/productos');
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/login');
  });
}
