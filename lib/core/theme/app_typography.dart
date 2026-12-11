import 'package:material_ui/material_ui.dart';

/// Tipografía del sistema de diseño del inventario tecnológico.
/// Utiliza Roboto y la escala tipográfica de Material Design 3.
class AppTypography {
  AppTypography._();

  static TextTheme apply(TextTheme base) {
    return base.apply(fontFamily: 'Roboto');
  }
}
