import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'ui/pages/galeria_page.dart';

class InventariosApp extends StatelessWidget {
  const InventariosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventario Tecnológico',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const GaleriaPage(),
    );
  }
}
