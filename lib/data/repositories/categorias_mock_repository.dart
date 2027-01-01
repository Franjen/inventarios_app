import '../../core/errors/app_exception.dart';
import '../mock/inventario_store.dart';
import '../models/models.dart';
import 'categorias_repository.dart';
import 'simulated_network.dart';

/// Gestiona las operaciones simuladas de categorías.
class CategoriasMockRepository implements CategoriasRepository {
  CategoriasMockRepository(this._store, this._network);

  final InventarioStore _store;
  final SimulatedNetwork _network;

  /// Consulta todas las categorías.
  @override
  Future<List<Categoria>> listar() {
    return _network.ejecutar(
      () => List<Categoria>.unmodifiable(_store.categorias),
    );
  }

  /// Consulta una categoría por su identificador.
  @override
  Future<Categoria> obtener(String id) {
    return _network.ejecutar(() => _store.categorias[_buscarIndice(id)]);
  }

  /// Crea una categoría nueva.
  @override
  Future<Categoria> crear(Categoria categoria) {
    return _network.ejecutar(() {
      _validarNombre(categoria.nombre);

      final nueva = Categoria(
        id: _store.generarId('c'),
        nombre: categoria.nombre.trim(),
        descripcion: categoria.descripcion,
      );

      _store.categorias.add(nueva);

      return nueva;
    });
  }

  /// Actualiza una categoría existente.
  @override
  Future<Categoria> actualizar(Categoria categoria) {
    return _network.ejecutar(() {
      final indice = _buscarIndice(categoria.id);

      _validarNombre(categoria.nombre, excluirId: categoria.id);

      final actualizada = categoria.copyWith(nombre: categoria.nombre.trim());

      _store.categorias[indice] = actualizada;

      return actualizada;
    });
  }

  /// Elimina una categoría que no tenga productos asociados.
  @override
  Future<void> eliminar(String id) {
    return _network.ejecutar<void>(() {
      final indice = _buscarIndice(id);

      final tieneProductos = _store.productos.any(
        (producto) => producto.categoriaId == id,
      );

      if (tieneProductos) {
        throw const AppException(
          'No se puede eliminar una categoría con productos asociados.',
          codigo: 409,
        );
      }

      _store.categorias.removeAt(indice);
    });
  }

  int _buscarIndice(String id) {
    final indice = _store.categorias.indexWhere(
      (categoria) => categoria.id == id,
    );

    if (indice == -1) {
      throw const AppException('Categoría no encontrada.', codigo: 404);
    }

    return indice;
  }

  void _validarNombre(String nombre, {String? excluirId}) {
    final normalizado = nombre.trim().toLowerCase();

    if (normalizado.isEmpty) {
      throw const AppException('El nombre es obligatorio.', codigo: 400);
    }

    final duplicado = _store.categorias.any(
      (categoria) =>
          categoria.id != excluirId &&
          categoria.nombre.trim().toLowerCase() == normalizado,
    );

    if (duplicado) {
      throw const AppException(
        'Ya existe una categoría con ese nombre.',
        codigo: 409,
      );
    }
  }
}
