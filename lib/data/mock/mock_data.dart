import '../models/categoria.dart';
import '../models/enums.dart';
import '../models/movimiento.dart';
import '../models/producto.dart';
import '../models/usuario.dart';

/// Datos temporales para el prototipo del inventario.
/// Posteriormente serán reemplazados por los repositorios
/// y la conexión con la API del backend.
class MockData {
  MockData._();

  static const usuarios = <Usuario>[
    Usuario(
      id: 'u1',
      nombre: 'Administrador',
      email: 'admin@inventarios.com',
      rol: RolUsuario.admin,
    ),
    Usuario(
      id: 'u2',
      nombre: 'Bodeguero',
      email: 'bodeguero@inventarios.com',
      rol: RolUsuario.bodeguero,
    ),
  ];

  static const categorias = <Categoria>[
    Categoria(
      id: 'c1',
      nombre: 'Computación',
      descripcion: 'Computadoras y laptops',
    ),
    Categoria(
      id: 'c2',
      nombre: 'Periféricos',
      descripcion: 'Accesorios para computadoras',
    ),
    Categoria(
      id: 'c3',
      nombre: 'Redes',
      descripcion: 'Equipos de conectividad',
    ),
    Categoria(
      id: 'c4',
      nombre: 'Almacenamiento',
      descripcion: 'Discos y memorias',
    ),
    Categoria(
      id: 'c5',
      nombre: 'Electrónica',
      descripcion: 'Componentes y adaptadores',
    ),
  ];

  static const productos = <Producto>[
    Producto(
      id: 'p1',
      codigo: 'COM-0001',
      nombre: 'Laptop Lenovo ThinkPad',
      descripcion: 'Laptop Intel Core i5, 16 GB RAM y SSD de 512 GB.',
      precio: 749.99,
      stock: 25,
      stockMinimo: 5,
      categoriaId: 'c1',
    ),
    Producto(
      id: 'p2',
      codigo: 'PER-0002',
      nombre: 'Mouse inalámbrico Logitech',
      descripcion: 'Mouse óptico inalámbrico con conexión USB.',
      precio: 19.99,
      stock: 3,
      stockMinimo: 5,
      categoriaId: 'c2',
    ),
    Producto(
      id: 'p3',
      codigo: 'PER-0003',
      nombre: 'Teclado mecánico',
      descripcion: 'Teclado USB con iluminación RGB.',
      precio: 45.00,
      stock: 0,
      stockMinimo: 5,
      categoriaId: 'c2',
    ),
    Producto(
      id: 'p4',
      codigo: 'RED-0004',
      nombre: 'Router TP-Link',
      descripcion: 'Router inalámbrico de doble banda.',
      precio: 59.99,
      stock: 12,
      stockMinimo: 4,
      categoriaId: 'c3',
    ),
    Producto(
      id: 'p5',
      codigo: 'ALM-0005',
      nombre: 'Disco SSD Kingston 480 GB',
      descripcion: 'Unidad de almacenamiento SSD SATA.',
      precio: 39.99,
      stock: 18,
      stockMinimo: 5,
      categoriaId: 'c4',
    ),
    Producto(
      id: 'p6',
      codigo: 'ELE-0031',
      nombre: 'Adaptador HDMI',
      descripcion: 'Adaptador USB-C a HDMI.',
      precio: 15.50,
      stock: 2,
      stockMinimo: 5,
      categoriaId: 'c5',
    ),
    Producto(
      id: 'p7',
      codigo: 'COM-0007',
      nombre: 'Monitor Samsung 24 pulgadas',
      descripcion: 'Monitor LED Full HD.',
      precio: 129.99,
      stock: 10,
      stockMinimo: 3,
      categoriaId: 'c1',
    ),
    Producto(
      id: 'p8',
      codigo: 'ALM-0008',
      nombre: 'Memoria USB 64 GB',
      descripcion: 'Memoria portátil USB 3.0.',
      precio: 12.50,
      stock: 0,
      stockMinimo: 10,
      categoriaId: 'c4',
    ),
  ];

  static final movimientos = <Movimiento>[
    Movimiento(
      id: 'm1',
      productoId: 'p1',
      tipo: TipoMovimiento.entrada,
      cantidad: 10,
      fecha: DateTime(2026, 12, 10, 9, 30),
      motivo: 'Compra a proveedor',
    ),
    Movimiento(
      id: 'm2',
      productoId: 'p2',
      tipo: TipoMovimiento.salida,
      cantidad: 5,
      fecha: DateTime(2026, 12, 10, 11, 15),
      motivo: 'Entrega a departamento administrativo',
    ),
    Movimiento(
      id: 'm3',
      productoId: 'p4',
      tipo: TipoMovimiento.entrada,
      cantidad: 8,
      fecha: DateTime(2026, 12, 11, 10, 0),
      motivo: 'Reposición de inventario',
    ),
    Movimiento(
      id: 'm4',
      productoId: 'p3',
      tipo: TipoMovimiento.salida,
      cantidad: 3,
      fecha: DateTime(2026, 12, 11, 15, 45),
      motivo: 'Entrega de equipos',
    ),
  ];

  static Categoria categoriaPorId(String id) {
    return categorias.firstWhere((item) => item.id == id);
  }

  static Producto productoPorId(String id) {
    return productos.firstWhere((item) => item.id == id);
  }
}
