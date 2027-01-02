import '../models/models.dart';

/// Contrato utilizado por Provider sin conocer Dio ni el almacenamiento.
abstract class ProductosRepository {
  Future<List<Producto>> listar();

  Future<PaginaProductos> listarPagina({
    int pagina = 1,
    int limite = 10,
    String? busqueda,
    String? categoriaId,
  });

  Future<Producto> obtener(String id);
  Future<Producto> crear(Producto producto);
  Future<Producto> actualizar(Producto producto);
  Future<void> eliminar(String id);
}
