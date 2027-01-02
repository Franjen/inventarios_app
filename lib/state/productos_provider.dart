import '../data/models/models.dart';
import '../data/repositories/repositories.dart';
import 'carga_notifier.dart';

/// Administra productos, búsqueda, filtros y paginación mediante un contrato.
class ProductosProvider extends CargaNotifier {
  ProductosProvider(
    this._repository, {
    this.limite = 10,
    this.generacionSesion = 0,
  });

  final int generacionSesion;

  final ProductosRepository _repository;
  final int limite;
  final Map<String, Producto> _productosPorId = {};
  List<Producto> _productos = [];

  int _pagina = 1;
  int _totalPaginas = 0;
  int _total = 0;
  String _busqueda = '';
  String? _categoriaId;

  bool _consultando = false;
  bool _consultaPendiente = false;
  bool _haCargado = false;

  /// Permite conservar el listado durante las consultas posteriores.
  bool get haCargado => _haCargado;

  List<Producto> get productos => List<Producto>.unmodifiable(_productos);
  int get pagina => _pagina;
  int get totalPaginas => _totalPaginas;
  int get total => _total;
  String get busqueda => _busqueda;
  String? get categoriaId => _categoriaId;

  /// Consulta la página actual; una búsqueda nueva no queda descartada
  /// si todavía existe una solicitud en curso.
  Future<bool> cargar() async {
    if (_consultando) {
      _consultaPendiente = true;
      // Refleja de inmediato la última selección, aunque la petición siga activa.
      notifyListeners();
      return false;
    }
    if (cargando) return false;

    _consultando = true;
    try {
      bool resultado;
      do {
        _consultaPendiente = false;
        final solicitada = _pagina;
        final consulta = _busqueda;
        final categoria = _categoriaId;

        resultado = await ejecutar(() async {
          var datos = await _repository.listarPagina(
            pagina: solicitada,
            limite: limite,
            busqueda: consulta,
            categoriaId: categoria,
          );

          if (_consultaPendiente) return;

          // Si se elimina el último registro de una página, vuelve
          // a la última página existente sin perder los filtros.
          if (datos.totalPaginas > 0 && solicitada > datos.totalPaginas) {
            datos = await _repository.listarPagina(
              pagina: datos.totalPaginas,
              limite: limite,
              busqueda: consulta,
              categoriaId: categoria,
            );
          }
          if (_consultaPendiente) return;

          _pagina = datos.totalPaginas == 0 ? 1 : datos.pagina;
          _totalPaginas = datos.totalPaginas;
          _total = datos.total;
          _productos = datos.productos;
          _haCargado = true;
          for (final producto in datos.productos) {
            _productosPorId[producto.id] = producto;
          }
        });
      } while (_consultaPendiente);
      return resultado;
    } finally {
      _consultando = false;
    }
  }

  /// Cambia la búsqueda y la categoría, reiniciando la paginación.
  Future<bool> filtrar({required String busqueda, String? categoriaId}) {
    _busqueda = busqueda.trim();
    _categoriaId = categoriaId;
    _pagina = 1;
    return cargar();
  }

  Future<bool> irPagina(int pagina) {
    if (cargando || pagina < 1 || pagina > _totalPaginas) {
      return Future.value(false);
    }
    _pagina = pagina;
    return cargar();
  }

  Producto? buscarPorId(String id) => _productosPorId[id];

  /// Obtiene el detalle autoritativo antes de abrir la pantalla.
  Future<Producto?> consultarDetalle(String id) async {
    Producto? producto;
    final resultado = await ejecutar(() async {
      final encontrado = await _repository.obtener(id);
      _reemplazar(encontrado);
      producto = encontrado;
    });
    return resultado ? producto : null;
  }

  Future<bool> crear(Producto producto) async {
    final guardado = await ejecutar(() async {
      final nuevo = await _repository.crear(producto);
      _productosPorId[nuevo.id] = nuevo;
    });
    // La escritura ya fue exitosa aunque una recarga posterior falle.
    if (guardado) await cargar();
    return guardado;
  }

  Future<bool> actualizar(Producto producto) async {
    final guardado = await ejecutar(() async {
      final actualizado = await _repository.actualizar(producto);
      _reemplazar(actualizado);
    });
    if (guardado) await cargar();
    return guardado;
  }

  Future<bool> eliminar(String id) async {
    final eliminado = await ejecutar(() async {
      await _repository.eliminar(id);
      _productosPorId.remove(id);
      _productos = _productos.where((item) => item.id != id).toList();
    });
    if (eliminado) await cargar();
    return eliminado;
  }

  /// Sincroniza el stock cuando el repositorio de movimientos lo devuelve.
  void sincronizarProducto(Producto producto) {
    _reemplazar(producto);
    notifyListeners();
  }

  void _reemplazar(Producto producto) {
    _productosPorId[producto.id] = producto;
    _productos = [
      for (final item in _productos)
        if (item.id == producto.id) producto else item,
    ];
  }
}
