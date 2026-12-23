import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';

import '../../data/models/models.dart';
import '../atoms/atoms.dart';
import '../organisms/organisms.dart';

/// Perfil reutilizable para ADMIN y BODEGUERO.
class PerfilPage extends StatelessWidget {
  const PerfilPage({
    super.key,
    required this.usuario,
    required this.onCerrarSesion,
  });

  final Usuario usuario;
  final VoidCallback onCerrarSesion;

  /// Solicita confirmación antes de cerrar la sesión.
  Future<void> _confirmarSalida(BuildContext context) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;

        return AlertDialog(
          title: const Text('¿Cerrar sesión?'),
          content: const Text(
            'Tendrás que iniciar sesión de nuevo para continuar.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: colors.error),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Cerrar sesión'),
            ),
          ],
        );
      },
    );

    if (confirmado == true && context.mounted) {
      onCerrarSesion();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;

    final esAdmin = usuario.esAdmin;

    return Scaffold(
      appBar: const AppTopBar(titulo: 'Perfil'),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Spacing.lg),
          children: [
            // Información del usuario autenticado.
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: colors.onPrimaryContainer,
                    ),
                  ),

                  const SizedBox(height: Spacing.sm),

                  Text(
                    usuario.nombre,
                    style: text.titleLarge,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: Spacing.sm),

                  Text(
                    usuario.email,
                    style: text.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: Spacing.sm),

                  // Distintivo del rol del usuario.
                  Container(
                    height: 28,
                    padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                    decoration: BoxDecoration(
                      color: colors.tertiaryContainer,
                      borderRadius: BorderRadius.circular(Radii.sm),
                    ),
                    child: Text(
                      esAdmin ? 'ADMIN' : 'BODEGUERO',
                      style: text.labelMedium?.copyWith(
                        color: colors.onTertiaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: Spacing.md),

            // Cierre de sesión con confirmación.
            SizedBox(
              width: double.infinity,
              child: AppButton(
                label: 'Cerrar sesión',
                icon: Icons.logout,
                style: AppButtonStyle.tonal,
                onPressed: () => _confirmarSalida(context),
              ),
            ),

            const SizedBox(height: Spacing.md),

            // Permisos correspondientes a cada rol.
            Text(
              esAdmin
                  ? 'Puedes crear, editar y eliminar categorías y productos, y registrar movimientos.'
                  : 'Puedes consultar todo y registrar movimientos. No puedes crear, editar ni eliminar.',
              style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
