class Formatters {
  Formatters._();

  static const _meses = [
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];

  static String fecha(DateTime fecha) {
    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = _meses[fecha.month - 1];

    return '$dia $mes ${fecha.year}';
  }

  static String precio(double valor) {
    return '\$ ${valor.toStringAsFixed(2)}';
  }

  static String cantidadMovimiento(int cantidad) {
    return cantidad >= 0 ? '+$cantidad' : '−${cantidad.abs()}';
  }
}
