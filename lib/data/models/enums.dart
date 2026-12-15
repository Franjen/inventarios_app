/// Estados de disponibilidad de los productos.
enum EstadoProducto { disponible, stockBajo, agotado }

/// Tipos de movimientos del inventario.
enum TipoMovimiento { entrada, salida }

/// Roles de los usuarios del sistema.
enum RolUsuario { admin, bodeguero }

/// Etiquetas visibles de los estados.
extension EstadoProductoLabel on EstadoProducto {
  String get label => switch (this) {
    EstadoProducto.disponible => 'Disponible',
    EstadoProducto.stockBajo => 'Stock bajo',
    EstadoProducto.agotado => 'Agotado',
  };
}

extension TipoMovimientoLabel on TipoMovimiento {
  String get label => switch (this) {
    TipoMovimiento.entrada => 'Entrada',
    TipoMovimiento.salida => 'Salida',
  };
}

/// Etiquetas visibles de los roles de usuario.
extension RolUsuarioLabel on RolUsuario {
  String get label => switch (this) {
    RolUsuario.admin => 'ADMIN',
    RolUsuario.bodeguero => 'BODEGUERO',
  };
}
