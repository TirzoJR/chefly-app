import 'package:flutter/material.dart';
import 'package:chefly_app/handlers/sqlite_handler.dart';

class MyNotesScreen extends StatefulWidget {
  const MyNotesScreen({super.key});

  @override
  State<MyNotesScreen> createState() => _MyNotesScreenState();
}

class _MyNotesScreenState extends State<MyNotesScreen> {
  final SqliteHandler _dbHandler = SqliteHandler();
  List<Map<String, dynamic>> _misRecetas = [];
  bool _isLoading = true;

  // Controladores para el formulario
  final _tituloController = TextEditingController();
  final _descController = TextEditingController();
  final _ingredientesController = TextEditingController();
  final _personasController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarRecetas();
  }

  void _cargarRecetas() async {
    final datos = await _dbHandler.getRecetas();
    setState(() {
      _misRecetas = datos;
      _isLoading = false;
    });
  }

  void _agregarReceta() async {
    // Validamos que al menos tenga título
    if (_tituloController.text.isEmpty) return;

    await _dbHandler.insertReceta({
      'titulo': _tituloController.text,
      'descripcion': _descController.text,
      'ingredientes': _ingredientesController.text,
      'personas': int.tryParse(_personasController.text) ?? 1,
    });

    // Limpiamos y recargamos
    _tituloController.clear();
    _descController.clear();
    _ingredientesController.clear();
    _personasController.clear();
    Navigator.of(context).pop(); // Cerramos el diálogo
    _cargarRecetas(); // Refrescamos la lista

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('¡Nota guardada localmente! 📝')),
    );
  }

  void _borrarReceta(int id) async {
    await _dbHandler.deleteReceta(id);
    _cargarRecetas();
  }

  // Ventana flotante para agregar datos
  void _mostrarFormulario() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Nueva Nota de Receta"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: _tituloController, decoration: const InputDecoration(labelText: "Título de la receta", icon: Icon(Icons.title))),
              TextField(controller: _descController, decoration: const InputDecoration(labelText: "Descripción", icon: Icon(Icons.description))),
              TextField(controller: _ingredientesController, decoration: const InputDecoration(labelText: "Ingredientes", icon: Icon(Icons.list)), maxLines: 3),
              TextField(controller: _personasController, decoration: const InputDecoration(labelText: "Para cuántas personas", icon: Icon(Icons.people)), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton(onPressed: _agregarReceta, child: const Text("Guardar")),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mis Notas Personales"),
        backgroundColor: Colors.amber[700], // Color distintivo para notas
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _mostrarFormulario,
        backgroundColor: Colors.amber[700],
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _misRecetas.isEmpty
          ? const Center(child: Text("No tienes notas guardadas aún."))
          : ListView.builder(
        itemCount: _misRecetas.length,
        itemBuilder: (context, index) {
          final item = _misRecetas[index];
          return Card(
            margin: const EdgeInsets.all(8),
            elevation: 3,
            child: ExpansionTile(
              leading: CircleAvatar(
                backgroundColor: Colors.amber[200],
                child: Text("${item['personas']}"), // Muestra el número de personas
              ),
              title: Text(
                item['titulo'],
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(item['descripcion']),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text("Ingredientes:", style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(item['ingredientes']),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => _borrarReceta(item['id']),
                          icon: const Icon(Icons.delete, color: Colors.red),
                          label: const Text("Borrar Nota", style: TextStyle(color: Colors.red)),
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}