import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class SqliteHandler {
  static final SqliteHandler _instance = SqliteHandler._internal();
  factory SqliteHandler() => _instance;
  SqliteHandler._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'chefly_local.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {

        await db.execute('''
          CREATE TABLE mis_recetas(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            titulo TEXT,
            descripcion TEXT,
            ingredientes TEXT,
            personas INTEGER
          )
        ''');
      },
    );
  }

  // --- Funciones para el Blog de Notas ---

  // 1. Guardar una receta nueva
  Future<int> insertReceta(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('mis_recetas', row);
  }

  // 2. Leer todas las recetas guardadas
  Future<List<Map<String, dynamic>>> getRecetas() async {
    Database db = await database;
    return await db.query('mis_recetas', orderBy: "id DESC");
  }

  // 3. Borrar una receta
  Future<int> deleteReceta(int id) async {
    Database db = await database;
    return await db.delete('mis_recetas', where: 'id = ?', whereArgs: [id]);
  }
}