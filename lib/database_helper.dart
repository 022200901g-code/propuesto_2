// Importa la clase Libro (modelo de datos)
import 'package:propuesto_2/libros.dart';

// Importa la librería de SQLite para Flutter
import 'package:sqflite/sqflite.dart';

// Importa join para construir rutas de archivos en forma segura
import 'package:path/path.dart';

class DatabaseHelper {
  // Patrón Singleton: se crea una única instancia de la clase
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;

  // Instancia de la base de datos
  static Database? _database;

  // Constructor privado (para controlar la creación con Singleton)
  DatabaseHelper._internal();

  // Getter que devuelve la base de datos, inicializándola si aún no existe
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase(); // Inicializa BD si está vacía
    return _database!;
  }

  // Método privado que inicializa la base de datos
  Future<Database> _initDatabase() async {
    // Obtiene la ruta de almacenamiento de la BD en el dispositivo
    String path = join(await getDatabasesPath(), 'bdlibros.db');

    // Abre la BD (o la crea si no existe)
    return await openDatabase(
      path,
      onCreate: (db, version) {
        // Se ejecuta solo la primera vez que se crea la BD
        return db.execute(
          "CREATE TABLE libros (id INTEGER PRIMARY KEY AUTOINCREMENT, tituloLibro TEXT)",
        );
      },
      version: 1, // Versión de la BD (útil si quieres migraciones)
    );
  }

  // Inserta un nuevo libro en la tabla
  Future<void> insertLibro(Libro item) async {
    final db = await database; // Obtiene la BD
    await db.insert(
      'libros',
      item.toMap(), // Convierte el objeto Libro en mapa (clave/valor)
      conflictAlgorithm: ConflictAlgorithm.replace, // Si hay duplicado, reemplaza
    );
  }

  // Recupera todos los registros de la tabla "libros"
  Future<List<Libro>> getItems() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('libros');

    // Convierte cada registro en un objeto Libro
    return List.generate(maps.length, (i) {
      return Libro(
        id: maps[i]['id'],
        tituloLibro: maps[i]['tituloLibro'],
      );
    });
  }

  // Elimina registros de una tabla (general, no solo libros)
  Future<int> eliminar(
    String table, {
    String? where,          // Condición WHERE (ejemplo: id = ?)
    List<Object?>? whereArgs, // Argumentos de la condición
  }) async {
    final db = await _initDatabase();
    return await db.delete(table, where: where, whereArgs: whereArgs);
  }

  // Actualiza registros en una tabla (general)
  Future<int> actualizar(
    String table,
    Map<String, dynamic> values, { // Nuevos valores
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final db = await _initDatabase();
    return await db.update(table, values, where: where, whereArgs: whereArgs);
  }
}
