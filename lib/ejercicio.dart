import 'package:material_ui/material_ui.dart';

/// Punto de entrada independiente para el ejercicio de widgets.
/// No modifica el archivo principal de la aplicaciÃ³n.
void main() {
  runApp(const EjercicioApp());
}

/// AplicaciÃ³n temporal para demostrar los widgets bÃ¡sicos de Flutter.
class EjercicioApp extends StatelessWidget {
  const EjercicioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Oculta la etiqueta de depuraciÃ³n.
      debugShowCheckedModeBanner: false,

      home: Scaffold(
        // Centra la tarjeta del producto en la pantalla.
        body: Center(
          child: Row(
            // Organiza horizontalmente el icono y los datos.
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icono representativo del producto tecnolÃ³gico.
              const Icon(Icons.laptop_mac, size: 48, color: Color(0xFF00695C)),

              // SeparaciÃ³n horizontal entre el icono y los textos.
              const SizedBox(width: 16),

              // Organiza verticalmente los datos del producto.
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // CÃ³digo Ãºnico de identificaciÃ³n del producto.
                  const Text(
                    'SKU-0001',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),

                  // Nombre del producto tecnolÃ³gico.
                  const Text(
                    'Laptop Lenovo ThinkPad',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),

                  // Cantidad disponible en el inventario.
                  const Text(
                    'Stock: 12 unidades',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF00695C),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
