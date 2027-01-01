import '../models/models.dart';

/// Contrato independiente de la fuente de datos utilizada.
abstract interface class CategoriasRepository {
  Future<List<Categoria>> listar();

  Future<Categoria> obtener(String id);

  Future<Categoria> crear(Categoria categoria);

  Future<Categoria> actualizar(Categoria categoria);

  Future<void> eliminar(String id);
}
