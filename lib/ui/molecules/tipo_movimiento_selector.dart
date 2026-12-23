import 'package:material_ui/material_ui.dart';

import '../../data/models/models.dart';

class TipoMovimientoSelector extends StatelessWidget {
  const TipoMovimientoSelector({
    super.key,
    required this.seleccionado,
    required this.onChanged,
  });

  final TipoMovimiento seleccionado;
  final ValueChanged<TipoMovimiento> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<TipoMovimiento>(
        segments: const [
          ButtonSegment(
            value: TipoMovimiento.entrada,
            label: Text('Entrada'),
            icon: Icon(Icons.arrow_downward),
          ),
          ButtonSegment(
            value: TipoMovimiento.salida,
            label: Text('Salida'),
            icon: Icon(Icons.arrow_upward),
          ),
        ],
        selected: {seleccionado},
        onSelectionChanged: (valores) {
          onChanged(valores.first);
        },
      ),
    );
  }
}
