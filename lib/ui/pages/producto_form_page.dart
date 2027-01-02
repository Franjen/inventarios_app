import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/theme.dart';
import '../../data/models/models.dart';
import '../../state/state.dart';

import '../atoms/atoms.dart';

import '../organisms/organisms.dart';

/// Formulario reutilizable para crear y editar productos.
class ProductoFormPage extends StatefulWidget {
  const ProductoFormPage({
    super.key,
    required this.categorias,
    required this.productos,
    required this.onCancelar,
    required this.onGuardar,
    this.producto,
  });

  final List<Categoria> categorias;
  final List<Producto> productos;
  final Producto? producto;

  final VoidCallback onCancelar;
  final ValueChanged<Producto> onGuardar;

  @override
  State<ProductoFormPage> createState() => _ProductoFormPageState();
}

class _ProductoFormPageState extends State<ProductoFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _codigoController;
  late final TextEditingController _nombreController;
  late final TextEditingController _descripcionController;
  late final TextEditingController _precioController;
  late final TextEditingController _stockMinimoController;

  String? _categoriaId;

  bool get _esEdicion => widget.producto != null;

  @override
  void initState() {
    super.initState();

    final producto = widget.producto;

    // Si existe un producto, se cargan sus datos.
    _codigoController = TextEditingController(text: producto?.codigo ?? '');

    _nombreController = TextEditingController(text: producto?.nombre ?? '');

    _descripcionController = TextEditingController(
      text: producto?.descripcion ?? '',
    );

    _precioController = TextEditingController(
      text: producto?.precio.toStringAsFixed(2) ?? '',
    );

    _stockMinimoController = TextEditingController(
      text: producto?.stockMinimo.toString() ?? '5',
    );

    _categoriaId = producto?.categoriaId;
  }

  @override
  void dispose() {
    _codigoController.dispose();
    _nombreController.dispose();
    _descripcionController.dispose();
    _precioController.dispose();
    _stockMinimoController.dispose();

    super.dispose();
  }

  /// Comprueba que el código no esté repetido.
  String? _validarCodigo(String? valor) {
    final codigo = valor?.trim().toUpperCase() ?? '';

    if (codigo.isEmpty) {
      return 'Ingrese el código';
    }

    if (codigo.length > 30) {
      return 'Máximo 30 caracteres';
    }

    final duplicado = widget.productos.any(
      (producto) =>
          producto.codigo.toUpperCase() == codigo &&
          producto.id != widget.producto?.id,
    );

    if (duplicado) {
      return 'Ya existe un producto con ese código';
    }

    return null;
  }

  String? _validarNombre(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Ingrese el nombre';
    }

    if (valor.trim().length > 120) {
      return 'Máximo 120 caracteres';
    }
    return null;
  }

  String? _validarPrecio(String? valor) {
    final precio = double.tryParse((valor ?? '').trim().replaceAll(',', '.'));

    if (precio == null || !precio.isFinite || precio <= 0) {
      return 'Ingrese un precio mayor a cero';
    }

    final texto = (valor ?? '').trim().replaceAll(',', '.');
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(texto) ||
        precio > 9999999999.99) {
      return 'Ingrese un precio con máximo dos decimales';
    }
    return null;
  }

  String? _validarStockMinimo(String? valor) {
    final stock = int.tryParse((valor ?? '').trim());

    if (stock == null || stock < 0 || stock > 2147483647) {
      return 'Ingrese un número entero válido';
    }

    return null;
  }

  /// Construye el producto con los datos validados.
  void _guardar() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final producto = Producto(
      id: widget.producto?.id ?? '',

      codigo: _codigoController.text.trim().toUpperCase(),

      nombre: _nombreController.text.trim(),

      descripcion: _descripcionController.text.trim(),

      marca: widget.producto?.marca,
      activo: widget.producto?.activo ?? true,

      precio: double.parse(_precioController.text.trim().replaceAll(',', '.')),

      // El stock actual no se modifica desde el formulario.
      stock: widget.producto?.stock ?? 0,

      stockMinimo: int.parse(_stockMinimoController.text.trim()),

      categoriaId: _categoriaId!,
    );

    widget.onGuardar(producto);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final guardando = context.watch<ProductosProvider?>()?.cargando ?? false;

    return Scaffold(
      backgroundColor: colors.surface,

      appBar: AppTopBar(
        titulo: _esEdicion ? 'Editar producto' : 'Nuevo producto',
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
                label: 'Código',
                controller: _codigoController,
                validator: _validarCodigo,
              ),

              const SizedBox(height: Spacing.md),

              AppTextField(
                label: 'Nombre',
                controller: _nombreController,
                validator: _validarNombre,
              ),

              const SizedBox(height: Spacing.md),

              AppTextField(
                label: 'Descripción',
                controller: _descripcionController,
                validator: (valor) => (valor?.trim().length ?? 0) > 255
                    ? 'Máximo 255 caracteres'
                    : null,
              ),

              const SizedBox(height: Spacing.md),

              AppTextField(
                label: 'Precio',
                controller: _precioController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: _validarPrecio,
              ),

              const SizedBox(height: Spacing.md),

              AppTextField(
                label: 'Stock mínimo',
                controller: _stockMinimoController,
                keyboardType: TextInputType.number,
                validator: _validarStockMinimo,
                helper: 'El stock cambia solo con movimientos.',
              ),

              const SizedBox(height: Spacing.md),

              // Selector de categorías del inventario.
              DropdownButtonFormField<String>(
                initialValue:
                    widget.categorias.any((item) => item.id == _categoriaId)
                    ? _categoriaId
                    : null,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Categoría'),
                items: widget.categorias.map((categoria) {
                  return DropdownMenuItem<String>(
                    value: categoria.id,
                    child: Text(categoria.nombre),
                  );
                }).toList(),
                onChanged: (valor) {
                  setState(() {
                    _categoriaId = valor;
                  });
                },
                validator: (valor) {
                  if (valor == null ||
                      !widget.categorias.any((item) => item.id == valor)) {
                    return 'Seleccione una categoría';
                  }

                  return null;
                },
              ),

              const SizedBox(height: Spacing.md),

              // Acciones del formulario.
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppButton(
                    label: 'Cancelar',
                    style: AppButtonStyle.outlined,
                    onPressed: widget.onCancelar,
                  ),

                  const SizedBox(width: Spacing.sm),

                  AppButton(
                    label: guardando ? 'Guardando...' : 'Guardar',
                    onPressed: guardando ? null : _guardar,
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
