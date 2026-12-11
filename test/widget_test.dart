import 'package:flutter_test/flutter_test.dart';
import 'package:inventarios_app/main.dart';
import 'package:inventarios_app/core/theme/app_theme.dart';
import 'package:inventarios_app/core/theme/app_spacing.dart';
import 'package:inventarios_app/core/theme/app_radii.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // Comprueba que la aplicación inicia correctamente.
  testWidgets('Muestra el inventario tecnológico', (tester) async {
    await tester.pumpWidget(const InventariosApp());

    expect(find.text('Inventario Tecnológico'), findsOneWidget);
    expect(find.text('Guardar'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
  });

  // Verifica la configuración de Material Design 3.
  test('Los temas utilizan Material Design 3', () {
    expect(AppTheme.light.useMaterial3, isTrue);
    expect(AppTheme.dark.useMaterial3, isTrue);
  });

  // Comprueba los modos claro y oscuro.
  test('Los temas tienen la luminosidad correcta', () {
    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.dark.brightness, Brightness.dark);
  });

  // Verifica la configuración de Roboto.
  test('El tema utiliza la fuente Roboto', () {
    expect(AppTheme.light.textTheme.bodyMedium?.fontFamily, 'Roboto');
    expect(AppTheme.dark.textTheme.bodyMedium?.fontFamily, 'Roboto');
  });

  // Verifica los espaciados establecidos en Figma.
  test('Los espaciados coinciden con el diseño', () {
    expect(Spacing.xs, 4.0);
    expect(Spacing.sm, 8.0);
    expect(Spacing.md, 12.0);
    expect(Spacing.lg, 16.0);
    expect(Spacing.xl, 24.0);
    expect(Spacing.xxl, 32.0);
    expect(Spacing.xxxl, 48.0);
  });

  // Verifica los radios establecidos en Figma.
  test('Los radios coinciden con el diseño', () {
    expect(Radii.none, 0.0);
    expect(Radii.xs, 4.0);
    expect(Radii.sm, 8.0);
    expect(Radii.md, 12.0);
    expect(Radii.lg, 16.0);
    expect(Radii.xl, 28.0);
    expect(Radii.full, 999.0);
  });
}
