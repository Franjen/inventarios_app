import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/usuario.dart';
import '../atoms/app_button.dart';
import '../atoms/app_text_field.dart';
import '../molecules/app_snack_bar.dart';

/// Pantalla de acceso al inventario tecnológico.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.onLogin, required this.onRegistro});

  final ValueChanged<Usuario> onLogin;
  final VoidCallback onRegistro;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final _correoController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _ocultarPassword = true;

  @override
  void dispose() {
    _correoController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validarCorreo(String? value) {
    final correo = value?.trim() ?? '';

    if (correo.isEmpty) {
      return 'Ingresa tu correo';
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correo)) {
      return 'Ingresa un correo válido';
    }

    return null;
  }

  String? _validarPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Ingresa tu contraseña';
    }

    if (value.length < 8) {
      return 'Debe contener al menos 8 caracteres';
    }

    return null;
  }

  /// Autenticación temporal con usuarios simulados.

  /// Autenticación simulada para el prototipo.
  /// No representa un mecanismo de seguridad de producción.
  /// Posteriormente será reemplazada por NestJS y Dio.
  void _iniciarSesion() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Configuración temporal proporcionada durante la ejecución.
    const passwordDemo = String.fromEnvironment('DEMO_PASSWORD');

    if (passwordDemo.isEmpty) {
      AppSnackBar.show(
        context,
        message: 'Acceso de demostración no configurado',
        type: AppSnackBarType.error,
      );
      return;
    }

    final correo = _correoController.text.trim().toLowerCase();
    final password = _passwordController.text;

    Usuario? usuarioEncontrado;

    for (final usuario in MockData.usuarios) {
      if (usuario.email.toLowerCase() == correo) {
        usuarioEncontrado = usuario;
        break;
      }
    }

    if (usuarioEncontrado == null || password != passwordDemo) {
      AppSnackBar.show(
        context,
        message: 'Correo o contraseña incorrectos',
        type: AppSnackBarType.error,
      );
      return;
    }

    // Limpiar la contraseña después de validar el acceso.
    _passwordController.clear();

    widget.onLogin(usuarioEncontrado);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Padding(
                      padding: const EdgeInsets.all(Spacing.xl),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: colors.primaryContainer,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Icon(
                                  Icons.inventory_2,
                                  size: 36,
                                  color: colors.onPrimaryContainer,
                                ),
                              ),
                            ),
                            const SizedBox(height: Spacing.lg),
                            Text('Inventarios', style: text.headlineMedium),
                            const SizedBox(height: Spacing.lg),
                            Text(
                              'Inicia sesión para continuar',
                              style: text.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: Spacing.lg),
                            AppTextField(
                              label: 'Correo',
                              controller: _correoController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              validator: _validarCorreo,
                              suffixIcon: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Icon(
                                  Icons.mail,
                                  size: 24,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(height: Spacing.lg),
                            AppTextField(
                              label: 'Contraseña',
                              controller: _passwordController,
                              obscure: _ocultarPassword,
                              textInputAction: TextInputAction.done,
                              validator: _validarPassword,
                              suffixIcon: IconButton(
                                tooltip: _ocultarPassword
                                    ? 'Mostrar contraseña'
                                    : 'Ocultar contraseña',
                                icon: Icon(
                                  _ocultarPassword
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: colors.onSurfaceVariant,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _ocultarPassword = !_ocultarPassword;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(height: Spacing.lg),
                            AppButton(
                              label: 'Iniciar sesión',
                              onPressed: _iniciarSesion,
                            ),
                            const SizedBox(height: Spacing.lg),
                            AppButton(
                              label: 'Crear cuenta',
                              style: AppButtonStyle.text,
                              onPressed: widget.onRegistro,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
