import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';

import '../../data/models/models.dart';

import '../atoms/atoms.dart';

import '../organisms/organisms.dart';

/// Formulario para registrar entradas y salidas.
class MovimientoFormPage extends StatefulWidget {
  const MovimientoFormPage({
    super.key,
    required this.productos,
    required this.onCancelar,
    required this.onRegistrar,
    this.productoInicialId,
  });

  final List<Producto> productos;
  final String? productoInicialId;
  final VoidCallback onCancelar;

  final void Function(
    Producto producto,
    TipoMovimiento tipo,
    int cantidad,
    String motivo,
  )
  onRegistrar;

  @override
  State<MovimientoFormPage> createState() => _MovimientoFormPageState();
}

class _MovimientoFormPageState extends State<MovimientoFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _cantidadController = TextEditingController();
  final _motivoController = TextEditingController();

  TipoMovimiento _tipo = TipoMovimiento.entrada;
  Producto? _producto;

  @override
  void initState() {
    super.initState();

    // Precarga el producto cuando se accede desde su detalle.
    for (final producto in widget.productos) {
      if (producto.id == widget.productoInicialId) {
        _producto = producto;
        break;
      }
    }
  }

  @override
  void dispose() {
    _cantidadController.dispose();
    _motivoController.dispose();
    super.dispose();
  }

  /// Comprueba la cantidad y el stock disponible.
  String? _validarCantidad(String? valor) {
    final cantidad = int.tryParse((valor ?? '').trim());

    if (cantidad == null || cantidad <= 0) {
      return 'Ingrese una cantidad entera mayor a cero';
    }

    if (_tipo == TipoMovimiento.salida &&
        _producto != null &&
        cantidad > _producto!.stock) {
      return 'Stock insuficiente. Disponible: '
          '${_producto!.stock} uds';
    }

    return null;
  }

  void _registrar() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_producto == null) return;

    widget.onRegistrar(
      _producto!,
      _tipo,
      int.parse(_cantidadController.text.trim()),
      _motivoController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;

    return Scaffold(
      appBar: AppTopBar(
        titulo: 'Registrar movimiento',
        mostrarRegresar: true,
        onRegresar: widget.onCancelar,
      ),

      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(Spacing.lg),
            children: [
              // Selector de entrada o salida.
              SizedBox(
                height: 40,
                child: SegmentedButton<TipoMovimiento>(
                  segments: const [
                    ButtonSegment(
                      value: TipoMovimiento.entrada,
                      label: Text('Entrada'),
                    ),
                    ButtonSegment(
                      value: TipoMovimiento.salida,
                      label: Text('Salida'),
                    ),
                  ],
                  selected: {_tipo},
                  onSelectionChanged: (valores) {
                    setState(() {
                      _tipo = valores.first;
                    });
                  },
                ),
              ),

              const SizedBox(height: Spacing.md),

              // Selector con etiqueta dentro del campo.
              FormField<Producto>(
                initialValue: _producto,
                validator: (valor) {
                  return valor == null ? 'Seleccione un producto' : null;
                },
                builder: (field) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        constraints: const BoxConstraints(minHeight: 56),
                        padding: const EdgeInsets.symmetric(
                          horizontal: Spacing.lg,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(Radii.xs),
                          border: Border.all(
                            color: field.hasError
                                ? colors.error
                                : colors.outline,
                            width: field.hasError ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Producto',
                              style: text.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            DropdownButtonHideUnderline(
                              child: DropdownButton<Producto>(
                                value: _producto,
                                isExpanded: true,
                                isDense: true,
                                hint: const Text('Seleccione un producto'),
                                items: widget.productos.map((producto) {
                                  return DropdownMenuItem(
                                    value: producto,
                                    child: Text(
                                      producto.nombre,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (valor) {
                                  setState(() {
                                    _producto = valor;
                                  });
                                  field.didChange(valor);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Spacing.xs),
                      if (field.hasError)
                        Text(
                          field.errorText!,
                          style: text.bodySmall?.copyWith(color: colors.error),
                        )
                      else if (_producto != null)
                        Text(
                          'Stock actual: ${_producto!.stock} uds',
                          style: text.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  );
                },
              ),

              const SizedBox(height: Spacing.md),

              AppTextField(
                label: 'Cantidad',
                controller: _cantidadController,
                keyboardType: TextInputType.number,
                validator: _validarCantidad,
              ),

              const SizedBox(height: Spacing.md),

              AppTextField(
                label: 'Motivo (opcional)',
                controller: _motivoController,
              ),

              const SizedBox(height: Spacing.md),

              SizedBox(
                width: double.infinity,
                child: AppButton(
                  label: 'Registrar',
                  icon: Icons.check,
                  onPressed: _registrar,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
