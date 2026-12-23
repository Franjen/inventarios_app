import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import '../../data/models/models.dart';
import '../atoms/atoms.dart';

import '../organisms/organisms.dart';

/// Formulario reutilizable para crear y editar categorías.
class CategoriaFormPage extends StatefulWidget {
  const CategoriaFormPage({
    super.key,
    required this.categorias,
    required this.onCancelar,
    required this.onGuardar,
    this.categoria,
  });

  final List<Categoria> categorias;
  final Categoria? categoria;
  final VoidCallback onCancelar;
  final ValueChanged<Categoria> onGuardar;

  @override
  State<CategoriaFormPage> createState() => _CategoriaFormPageState();
}

class _CategoriaFormPageState extends State<CategoriaFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nombreController;
  late final TextEditingController _descripcionController;

  bool get _esEdicion => widget.categoria != null;

  @override
  void initState() {
    super.initState();

    _nombreController = TextEditingController(
      text: widget.categoria?.nombre ?? '',
    );

    _descripcionController = TextEditingController(
      text: widget.categoria?.descripcion ?? '',
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  /// Valida el nombre y evita categorías duplicadas.
  String? _validarNombre(String? valor) {
    final nombre = valor?.trim().toLowerCase() ?? '';

    if (nombre.isEmpty) {
      return 'Ingrese el nombre';
    }

    final duplicado = widget.categorias.any(
      (categoria) =>
          categoria.nombre.trim().toLowerCase() == nombre &&
          categoria.id != widget.categoria?.id,
    );

    if (duplicado) {
      return 'Ya existe una categoría con ese nombre';
    }

    return null;
  }

  /// Construye la categoría con los datos validados.
  void _guardar() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final descripcion = _descripcionController.text.trim();

    final categoria = Categoria(
      id: widget.categoria?.id ?? 'c${DateTime.now().microsecondsSinceEpoch}',
      nombre: _nombreController.text.trim(),
      descripcion: descripcion.isEmpty ? null : descripcion,
    );

    widget.onGuardar(categoria);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(
        titulo: _esEdicion ? 'Editar categoría' : 'Nueva categoría',
        mostrarRegresar: true,
        onRegresar: widget.onCancelar,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(Spacing.lg),
            children: [
              AppTextField(
                label: 'Nombre',
                controller: _nombreController,
                validator: _validarNombre,
              ),

              const SizedBox(height: Spacing.md),

              AppTextField(
                label: 'Descripción',
                controller: _descripcionController,
              ),

              const SizedBox(height: Spacing.md),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppButton(
                    label: 'Cancelar',
                    style: AppButtonStyle.outlined,
                    onPressed: widget.onCancelar,
                  ),

                  const SizedBox(width: Spacing.sm),

                  AppButton(label: 'Guardar', onPressed: _guardar),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
