import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';

// Punto de entrada principal de la aplicación.
void main() {
  runApp(const InventariosApp());
}

// Widget raíz del sistema de inventario tecnológico.
class InventariosApp extends StatelessWidget {
  const InventariosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Nombre de la aplicación.
      title: 'Inventario Tecnológico',

      // Oculta la etiqueta DEBUG.
      debugShowCheckedModeBanner: false,

      // Aplica los temas centralizados de Material Design 3.
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,

      // Utiliza el tema configurado en el dispositivo.
      themeMode: ThemeMode.system,

      // Pantalla temporal para comprobar el tema.
      home: const ThemePreviewPage(),
    );
  }
}

// Pantalla provisional de comprobación del sistema de diseño.
// No representa todavía una pantalla definitiva del examen.
class ThemePreviewPage extends StatelessWidget {
  const ThemePreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventario Tecnológico')),
      body: Center(
        child: FilledButton(
          // Acción temporal para comprobar el estilo del botón.
          onPressed: () {},
          child: const Text('Guardar'),
        ),
      ),
    );
  }
}
