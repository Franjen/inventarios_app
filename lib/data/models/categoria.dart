class Categoria {
  const Categoria({required this.id, required this.nombre, this.descripcion});

  final String id;
  final String nombre;
  final String? descripcion;

  Categoria copyWith({String? id, String? nombre, String? descripcion}) {
    return Categoria(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
    );
  }
}
