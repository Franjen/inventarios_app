import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/models.dart';

import '../molecules/molecules.dart';
import '../organisms/organisms.dart';
import '../templates/templates.dart';

/// Listado de categorías para ADMIN y BODEGUERO.
class CategoriasPage extends StatelessWidget {
  const CategoriasPage({
    super.key,
    required this.usuario,
    required this.onCrear,
    required this.onEditar,
    required this.onEliminar,
    required this.onConsultar,
  });

  final Usuario usuario;

  final VoidCallback onCrear;
  final ValueChanged<Categoria> onEditar;
  final ValueChanged<Categoria> onEliminar;
  final ValueChanged<Categoria> onConsultar;

  @override
  Widget build(BuildContext context) {
    // Datos simulados hasta implementar Provider.
    final categorias = MockData.categorias;
    final esAdmin = usuario.esAdmin;

    return ListaTemplate(
      titulo: 'Categorías',

      contenido: ListView.separated(
        padding: EdgeInsets.fromLTRB(
          Spacing.lg,
          Spacing.lg,
          Spacing.lg,
          esAdmin ? 88 : Spacing.lg,
        ),

        itemCount: categorias.length,

        separatorBuilder: (context, index) {
          return const SizedBox(height: Spacing.md);
        },

        itemBuilder: (context, index) {
          final categoria = categorias[index];

          return CategoriaTile(
            categoria: categoria,
            rol: usuario.rol,

            // El bodeguero solamente consulta.
            onTap: esAdmin ? null : () => onConsultar(categoria),

            // Acciones exclusivas del administrador.
            onEditar: esAdmin ? () => onEditar(categoria) : null,

            onEliminar: esAdmin ? () => onEliminar(categoria) : null,
          );
        },
      ),

      // El botón flotante solamente aparece para ADMIN.
      botonFlotante: esAdmin
          ? AppFab(tooltip: 'Nueva categoría', onPressed: onCrear)
          : null,
    );
  }
}
