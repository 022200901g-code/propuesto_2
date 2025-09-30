// Importa Flutter y los widgets
import 'package:flutter/material.dart';
// Importa el helper de la base de datos
import 'package:propuesto_2/database_helper.dart';
// Importa el modelo Libro
import 'libros.dart';

// Punto de entrada de la aplicación
void main() {
  runApp(const MainApp());
}

// Clase principal de la app
class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter demo Crud',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true, // Usa los nuevos estilos de Material 3
      ),
      home: const MyHomePage(), // Página inicial
    );
  }
}

// Pantalla principal (stateful porque cambia el estado con CRUD)
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

// Estado de la pantalla principal
class _MyHomePageState extends State<MyHomePage> {
  final DatabaseHelper _dbhelper = DatabaseHelper(); // Acceso a la BD
  final TextEditingController _EditTituloLibro = TextEditingController(); // Controlador del campo de texto
  List<Libro> _items = []; // Lista de libros (estado de la UI)

  @override
  void initState() {
    super.initState();
    _cargarListaLibros(); // Carga inicial de datos desde BD
  }

  // Obtiene todos los libros desde SQLite
  Future<void> _cargarListaLibros() async {
    final items = await _dbhelper.getItems();
    setState(() {
      _items = items; // Actualiza la lista en la UI
    });
  }

  // Inserta un nuevo libro
  void _agregarNuevoLibro(String tituloLibro) async {
    final nuevoLibro = Libro(tituloLibro: tituloLibro);
    await _dbhelper.insertLibro(nuevoLibro);
    print("SE AGREGO EL NUEVO LIBRO");
    _cargarListaLibros(); // Refresca la lista
  }

  // Muestra ventana emergente para agregar libro
  void _mostrarVentanaAgregar() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Agregar titulo"),
          content: TextField(
            controller: _EditTituloLibro,
            decoration: const InputDecoration(hintText: "Ingresa el titulo"),
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (_EditTituloLibro.text.isNotEmpty) {
                  _agregarNuevoLibro(_EditTituloLibro.text.toString());
                  _EditTituloLibro.clear(); // Limpia el campo después de agregar
                  Navigator.of(context).pop(); // Cierra el diálogo
                }
              },
              child: const Text("Agregar"),
            ),
          ],
        );
      },
    );
  }

  // Elimina un libro por ID
  void _eliminarLibro(int id) async {
    await _dbhelper.eliminar('libros', where: 'id = ?', whereArgs: [id]);
    _cargarListaLibros(); // Refresca la lista
  }

  // Mensaje de confirmación antes de eliminar
  void _mostrarMensajeModificar(int id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Confirmar eliminacion"),
          content: const Text(
            "¿Estas seguro de que quieres eliminar este libro?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Cancelar
              },
              child: const Text("Cancelar"),
            ),
            TextButton(
              onPressed: () {
                _eliminarLibro(id); // Elimina
                Navigator.of(context).pop(); // Cierra diálogo
              },
              child: const Text("Eliminar"),
            ),
          ],
        );
      },
    );
  }

  // Actualiza el título de un libro
  void _actualizarLibro(int id, String nuevoTitulo) async {
    await _dbhelper.actualizar(
      'libros',
      {'tituloLibro': nuevoTitulo},
      where: 'id = ?',
      whereArgs: [id],
    );
    _cargarListaLibros(); // Refresca la lista
  }

  // Ventana emergente para editar libro
  void _ventanaEditar(int id, String tituloActual) {
    TextEditingController tituloController = TextEditingController(
      text: tituloActual, // Se muestra el título actual
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Codificar Titulo del Libro"),
          content: TextField(
            controller: tituloController,
            decoration: const InputDecoration(
              hintText: "Escribe el nuevo titulo",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Cancelar
              },
              child: const Text("Cancelar"),
            ),
            TextButton(
              onPressed: () {
                if (tituloController.text.isNotEmpty) {
                  _actualizarLibro(id, tituloController.text.toString());
                }
                Navigator.of(context).pop(); // Guardar y cerrar
              },
              child: const Text("Guardar"),
            ),
          ],
        );
      },
    );
  }

  // Construcción de la interfaz
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("SqlLite Flutter"),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: ListView.separated(
        itemCount: _items.length, // Cantidad de libros
        separatorBuilder: (context, index) => const Divider(), // Línea divisoria
        itemBuilder: (context, index) {
          final libro = _items[index];
          return ListTile(
            title: Text(libro.tituloLibro),   // Muestra título
            subtitle: Text('Id: ${libro.id}'), // Muestra ID
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.grey),
              onPressed: () {
                _mostrarMensajeModificar(int.parse(libro.id.toString())); // Eliminar
              },
            ),
            onTap: () {
              _ventanaEditar(int.parse(libro.id.toString()), libro.tituloLibro); // Editar
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _mostrarVentanaAgregar, // Agregar nuevo libro
        child: const Icon(Icons.add),
      ),
    );
  }
}
