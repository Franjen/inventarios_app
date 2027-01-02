import '../data/models/models.dart';
import '../data/repositories/repositories.dart';
import 'carga_notifier.dart';

/// Administra el estado y las operaciones de categorías.
class CategoriasProvider extends CargaNotifier {
  CategoriasProvider(this._repository, {this.generacionSesion = 0});

  final int generacionSesion;

  final CategoriasRepository _repository;

  List<Categoria> _categorias = [];

  List<Categoria> get categorias => List<Categoria>.unmodifiable(_categorias);

  Future<bool> cargar() {
    return ejecutar(() async {
      _categorias = await _repository.listar();
    });
  }

  Categoria? buscarPorId(String id) {
    for (final categoria in _categorias) {
      if (categoria.id == id) return categoria;
    }

    return null;
  }

  Future<bool> crear(Categoria categoria) {
    return ejecutar(() async {
      final nueva = await _repository.crear(categoria);

      _categorias = [..._categorias, nueva];
    });
  }

  Future<bool> actualizar(Categoria categoria) {
    return ejecutar(() async {
      final actualizada = await _repository.actualizar(categoria);

      _categorias = [
        for (final item in _categorias)
          if (item.id == actualizada.id) actualizada else item,
      ];
    });
  }

  Future<bool> eliminar(String id) {
    return ejecutar(() async {
      await _repository.eliminar(id);

      _categorias = _categorias.where((item) => item.id != id).toList();
    });
  }
}
