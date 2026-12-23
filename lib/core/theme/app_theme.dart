import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_radii.dart';
import 'app_typography.dart';

/// Configuración visual centralizada del inventario tecnológico.
class AppTheme {
  AppTheme._();

  /// Tema claro.
  static ThemeData get light => _build(Brightness.light);

  /// Tema oscuro.
  static ThemeData get dark => _build(Brightness.dark);

  /// Genera el tema utilizando Material Design 3.
  static ThemeData _build(Brightness brightness) {
    final theme = ThemeData(
      useMaterial3: true,
      // Estilo centralizado de los campos de texto.
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.xs),
        ),
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.seed,
        brightness: brightness,
      ),
    );

    return theme.copyWith(textTheme: AppTypography.apply(theme.textTheme));
  }
}
