import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../Model/Estudiante.dart';
import '../Model/Profesores.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;
  static Future<Database>? _databaseFuture;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _databaseFuture ??= _initDatabase();
    _database = await _databaseFuture;
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'gestion_academica.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE estudiantes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        apellido TEXT NOT NULL,
        carrera TEXT NOT NULL,
        ciclo TEXT NOT NULL,
        email TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE profesores (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        apellido TEXT NOT NULL,
        especialidad TEXT NOT NULL,
        aula TEXT NOT NULL
      )
    ''');

    // Datos de ejemplo
    await db.insert('estudiantes', {
      'nombre': 'Luis Alexander',
      'apellido': 'Suica',
      'carrera': 'Electrónica',
      'ciclo': 'Ciclo 1',
      'email': 'luisAlex@gmail.com',
    });
    await db.insert('profesores', {
      'nombre': 'Carlos',
      'apellido': 'Mariategui Mendoza',
      'especialidad': 'Mecánica',
      'aula': 'AU',
    });
  }

  Future<List<Estudiante>> getEstudiantes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'estudiantes',
      orderBy: 'nombre ASC',
    );
    return maps.map((m) => Estudiante.fromMap(m)).toList();
  }

  Future<List<Estudiante>> searchEstudiantes(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'estudiantes',
      where: 'nombre LIKE ? OR apellido LIKE ? OR carrera LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'nombre ASC',
    );
    return maps.map((m) => Estudiante.fromMap(m)).toList();
  }

  Future<int> insertEstudiante(Estudiante e) async {
    final db = await database;
    final map = e.toMap()..remove('id');
    return await db.insert('estudiantes', map);
  }

  Future<int> updateEstudiante(Estudiante e) async {
    final db = await database;
    return await db.update(
      'estudiantes',
      e.toMap(),
      where: 'id = ?',
      whereArgs: [e.id],
    );
  }

  Future<int> deleteEstudiante(int id) async {
    final db = await database;
    return await db.delete('estudiantes', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Profesor>> getProfesores() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'profesores',
      orderBy: 'nombre ASC',
    );
    return maps.map((m) => Profesor.fromMap(m)).toList();
  }

  Future<List<Profesor>> searchProfesores(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'profesores',
      where: 'nombre LIKE ? OR apellido LIKE ? OR especialidad LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'nombre ASC',
    );
    return maps.map((m) => Profesor.fromMap(m)).toList();
  }

  Future<int> insertProfesor(Profesor p) async {
    final db = await database;
    final map = p.toMap()..remove('id');
    return await db.insert('profesores', map);
  }

  Future<int> updateProfesor(Profesor p) async {
    final db = await database;
    return await db.update(
      'profesores',
      p.toMap(),
      where: 'id = ?',
      whereArgs: [p.id],
    );
  }

  Future<int> deleteProfesor(int id) async {
    final db = await database;
    return await db.delete('profesores', where: 'id = ?', whereArgs: [id]);
  }
}
