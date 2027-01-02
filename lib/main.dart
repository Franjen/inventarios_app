import 'package:material_ui/material_ui.dart';

import 'app.dart';

void main() {
  // Inicializa los canales de plataforma utilizados por el almacenamiento seguro.
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const InventariosApp());
}
