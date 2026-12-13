import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../data/models/enums.dart';
import '../atoms/app_button.dart';
import '../atoms/app_text_field.dart';
import '../atoms/status_badge.dart';
import '../molecules/app_snack_bar.dart';
import '../molecules/filter_chips_row.dart';
import '../molecules/search_field.dart';

class GaleriaPage extends StatefulWidget {
  const GaleriaPage({super.key});

  @override
  State<GaleriaPage> createState() => _GaleriaPageState();
}

class _GaleriaPageState extends State<GaleriaPage> {
  final _searchController = TextEditingController();

  final _codigoController = TextEditingController(text: 'ELE-0031');

  final _errorController = TextEditingController(text: 'ELE-0031');

  String _filtro = 'Todos';
  String _busqueda = '';

  @override
  void dispose() {
    _searchController.dispose();
    _codigoController.dispose();
    _errorController.dispose();
    super.dispose();
  }

  Widget _seccion(String titulo, Widget contenido) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: Spacing.md),
        contenido,
      ],
    );
  }

  void _mostrarMensaje(String mensaje, AppSnackBarType tipo) {
    AppSnackBar.show(context, message: mensaje, type: tipo);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Galería de componentes')),
      body: ListView(
        padding: const EdgeInsets.all(Spacing.lg),
        children: [
          Text(
            'Inventario Tecnológico',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: Spacing.sm),
          const Text('Sistema de diseño · Material Design 3'),
          const SizedBox(height: Spacing.xxl),

          // Botones normales y deshabilitados.
          _seccion(
            'Botones',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final estilo in AppButtonStyle.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Spacing.sm),
                    child: Wrap(
                      spacing: Spacing.lg,
                      runSpacing: Spacing.sm,
                      children: [
                        AppButton(
                          label: 'Guardar',
                          style: estilo,
                          onPressed: () => _mostrarMensaje(
                            'Botón seleccionado',
                            AppSnackBarType.info,
                          ),
                        ),
                        AppButton(
                          label: 'Guardar',
                          style: estilo,
                          onPressed: null,
                        ),
                      ],
                    ),
                  ),
                AppButton(
                  label: 'Nuevo producto',
                  icon: Icons.add,
                  onPressed: () =>
                      _mostrarMensaje('Nuevo producto', AppSnackBarType.info),
                ),
              ],
            ),
          ),

          const SizedBox(height: Spacing.xxl),

          // Estados de productos y movimientos.
          _seccion(
            'Indicadores de estado',
            const Wrap(
              spacing: Spacing.sm,
              runSpacing: Spacing.sm,
              children: [
                StatusBadge.producto(EstadoProducto.disponible),
                StatusBadge.producto(EstadoProducto.stockBajo),
                StatusBadge.producto(EstadoProducto.agotado),
                StatusBadge.tipo(TipoMovimiento.entrada),
                StatusBadge.tipo(TipoMovimiento.salida),
              ],
            ),
          ),

          const SizedBox(height: Spacing.xxl),

          // Campos normales y con errores.
          _seccion(
            'Campos de texto',
            Column(
              children: [
                AppTextField(
                  label: 'Código',
                  controller: _codigoController,
                  helper: 'Ayuda opcional',
                ),
                const SizedBox(height: Spacing.lg),
                AppTextField(
                  label: 'Código',
                  controller: _errorController,
                  error: 'Ya existe un producto con ese código',
                ),
              ],
            ),
          ),

          const SizedBox(height: Spacing.xxl),

          // Búsqueda interactiva.
          _seccion(
            'Búsqueda',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SearchField(
                  controller: _searchController,
                  hint: 'Buscar producto',
                  onChanged: (value) {
                    setState(() => _busqueda = value);
                  },
                  onClear: () {
                    _searchController.clear();
                    setState(() => _busqueda = '');
                  },
                ),
                const SizedBox(height: Spacing.sm),
                Text(
                  _busqueda.isEmpty
                      ? 'Sin búsqueda activa'
                      : 'Buscando: $_busqueda',
                ),
              ],
            ),
          ),

          const SizedBox(height: Spacing.xxl),

          // Filtros interactivos.
          _seccion(
            'Filtros',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FilterChipsRow(
                  options: const [
                    'Todos',
                    'Disponible',
                    'Stock bajo',
                    'Agotado',
                  ],
                  selected: _filtro,
                  onSelected: (value) {
                    setState(() => _filtro = value);
                  },
                ),
                const SizedBox(height: Spacing.sm),
                Text('Filtro seleccionado: $_filtro'),
              ],
            ),
          ),

          const SizedBox(height: Spacing.xxl),

          // Notificaciones del sistema.
          _seccion(
            'Notificaciones',
            Wrap(
              spacing: Spacing.sm,
              runSpacing: Spacing.sm,
              children: [
                AppButton(
                  label: 'Éxito',
                  onPressed: () => _mostrarMensaje(
                    'Producto guardado correctamente',
                    AppSnackBarType.success,
                  ),
                ),
                AppButton(
                  label: 'Error',
                  style: AppButtonStyle.outlined,
                  onPressed: () => _mostrarMensaje(
                    'Stock insuficiente',
                    AppSnackBarType.error,
                  ),
                ),
                AppButton(
                  label: 'Información',
                  style: AppButtonStyle.tonal,
                  onPressed: () => _mostrarMensaje(
                    'Inventario actualizado',
                    AppSnackBarType.info,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: Spacing.xxxl),
        ],
      ),
    );
  }
}
