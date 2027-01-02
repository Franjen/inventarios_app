import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/theme.dart';
import '../../core/errors/app_exception.dart';
import '../../state/state.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/models.dart';

import '../atoms/atoms.dart';

import '../molecules/molecules.dart';

/// Pantalla de registro de nuevos bodegueros.
class RegistroPage extends StatefulWidget {
  const RegistroPage({
    super.key,
    required this.onRegistro,
    required this.onLogin,
  });

  final ValueChanged<Usuario> onRegistro;
  final VoidCallback onLogin;

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  final _formKey = GlobalKey<FormState>();

  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _ocultarPassword = true;
  bool _registrando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Valida el nombre del nuevo usuario.
  String? _validarNombre(String? value) {
    final nombre = value?.trim() ?? '';

    if (nombre.isEmpty) {
      return 'Ingresa tu nombre';
    }

    if (nombre.length < 2) {
      return 'Ingresa un nombre válido';
    }

    if (nombre.length > 120) return 'Máximo 120 caracteres';
    return null;
  }

  /// Comprueba el formato del correo electrónico.
  String? _validarCorreo(String? value) {
    final correo = value?.trim() ?? '';

    if (correo.isEmpty) {
      return 'Ingresa tu correo';
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correo)) {
      return 'Ingresa un correo válido';
    }

    if (correo.length > 254) return 'Máximo 254 caracteres';
    return null;
  }

  /// La contraseña debe contener ocho caracteres.
  String? _validarPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Ingresa tu contraseña';
    }

    if (value.length < 8) {
      return 'Debe contener al menos 8 caracteres';
    }

    if (utf8.encode(value).length > 72) return 'Máximo 72 bytes';
    return null;
  }

  /// Registra en la API y vuelve al acceso; el registro no devuelve un JWT.
  Future<void> _registrar() async {
    if (_registrando || !_formKey.currentState!.validate()) {
      return;
    }
    if (context.read<SesionProvider>().modoReal) {
      setState(() => _registrando = true);
      try {
        await context.read<SesionProvider>().registrar(
          nombre: _nombreController.text.trim(),
          email: _correoController.text.trim(),
          password: _passwordController.text,
        );
        if (!mounted) return;
        _passwordController.clear();
        AppSnackBar.show(
          context,
          message: 'Cuenta creada. Inicia sesión para continuar.',
          type: AppSnackBarType.success,
        );
        widget.onLogin();
      } on AppException catch (error) {
        if (mounted) {
          AppSnackBar.show(
            context,
            message: error.mensaje,
            type: AppSnackBarType.error,
          );
        }
      } finally {
        if (mounted) setState(() => _registrando = false);
      }
      return;
    }

    // Conserva el prototipo simulado para las pruebas existentes.

    final correo = _correoController.text.trim().toLowerCase();

    final existe = MockData.usuarios.any(
      (usuario) => usuario.email.toLowerCase() == correo,
    );

    if (existe) {
      AppSnackBar.show(
        context,
        message: 'El correo ya está registrado',
        type: AppSnackBarType.error,
      );

      return;
    }

    final usuario = Usuario(
      id: 'demo-${DateTime.now().microsecondsSinceEpoch}',
      nombre: _nombreController.text.trim(),
      email: correo,
      rol: RolUsuario.bodeguero,
    );

    widget.onRegistro(usuario);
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
                            Text('Crear cuenta', style: text.headlineMedium),
                            const SizedBox(height: Spacing.lg),
                            Text(
                              'Tu rol será BODEGUERO.',
                              style: text.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: Spacing.lg),
                            AppTextField(
                              label: 'Nombre',
                              controller: _nombreController,
                              validator: _validarNombre,
                              keyboardType: TextInputType.name,
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: Spacing.lg),
                            AppTextField(
                              label: 'Correo',
                              controller: _correoController,
                              validator: _validarCorreo,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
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
                              validator: _validarPassword,
                              helper: 'Mínimo 8 caracteres.',
                              obscure: _ocultarPassword,
                              textInputAction: TextInputAction.done,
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
                              label: _registrando
                                  ? 'Registrando...'
                                  : 'Registrarme',
                              onPressed: _registrando ? null : _registrar,
                            ),
                            const SizedBox(height: Spacing.lg),
                            AppButton(
                              label: 'Ya tengo cuenta',
                              style: AppButtonStyle.text,
                              onPressed: _registrando ? null : widget.onLogin,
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
