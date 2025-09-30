// Modelo de datos: representa un libro en la aplicación y en la base de datos
class Libro {
  int? id;               // ID único del libro (nullable porque lo genera SQLite)
  String tituloLibro;    // Campo obligatorio: título del libro

  // Constructor: permite crear un objeto Libro
  Libro({this.id, required this.tituloLibro});

  // Convierte un objeto Libro en un mapa (clave-valor) para SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,                   // Clave 'id' → valor de la propiedad id
      'tituloLibro': tituloLibro, // Clave 'tituloLibro' → valor del título
    };
  }

  // Convierte un mapa (desde SQLite) en un objeto Libro
  factory Libro.fromMap(Map<String, dynamic> map) {
    return Libro(
      id: map['id'],
      tituloLibro: map['tituloLibro'],
    );
  }
}
