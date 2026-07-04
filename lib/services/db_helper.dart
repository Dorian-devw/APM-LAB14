import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/movie.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('cinekeep.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';
    const doubleType = 'REAL NOT NULL';

    await db.execute('''
      CREATE TABLE movies (
        id $idType,
        title $textType,
        director $textType,
        year $integerType,
        rating $doubleType,
        review $textType,
        watched $integerType,
        posterUrl $textType
      )
    ''');
  }

  // --- OPERACIONES CRUD ---

  // Crear (Insertar)
  Future<int> createMovie(Movie movie) async {
    final db = await instance.database;
    return await db.insert('movies', movie.toMap());
  }

  // Leer todas
  Future<List<Movie>> readAllMovies() async {
    final db = await instance.database;
    final result = await db.query('movies', orderBy: 'title ASC');

    return result.map((json) => Movie.fromMap(json)).toList();
  }

  // Leer una específica
  Future<Movie?> readMovie(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'movies',
      columns: ['id', 'title', 'director', 'year', 'rating', 'review', 'watched', 'posterUrl'],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Movie.fromMap(maps.first);
    } else {
      return null;
    }
  }

  // Actualizar
  Future<int> updateMovie(Movie movie) async {
    final db = await instance.database;
    return db.update(
      'movies',
      movie.toMap(),
      where: 'id = ?',
      whereArgs: [movie.id],
    );
  }

  // Eliminar
  Future<int> deleteMovie(int id) async {
    final db = await instance.database;
    return await db.delete(
      'movies',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Cerrar base de datos
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
