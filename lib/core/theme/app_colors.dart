import 'package:material_ui/material_ui.dart';

/// Centraliza los colores utilizados en el inventario tecnológico.
///
/// Permite modificar la identidad visual de toda la aplicación
/// desde un único archivo.
class AppColors {
  // Evita crear instancias de esta clase.
  AppColors._();

  // Color semilla principal de Material Design 3.
  static const Color seed = Color(0xFF00695C);

  // Representa operaciones exitosas y entradas de inventario.
  static const Color success = Color(0xFF2E7D32);

  // Representa advertencias y productos con stock bajo.
  static const Color warning = Color(0xFFF9A825);

  // Representa errores y alertas críticas.
  static const Color error = Color(0xFFC62828);

  // Representa mensajes informativos.
  static const Color info = Color(0xFF1565C0);
}
