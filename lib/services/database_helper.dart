import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/book_model.dart';

class DatabaseHelper {
  // Singleton pattern to ensure only one database instance exists
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('literamind.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // Creating the books table according to rubric requirements
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE books (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        authors TEXT NOT NULL,
        thumbnailUrl TEXT,
        description TEXT,
        aiTeaser TEXT,
        readingStatus TEXT
      )
    ''');
  }

  // --- DAO (Data Access Object) Operations ---

  // Create / Insert
  Future<int> insertBook(BookModel book) async {
    final db = await instance.database;
    return await db.insert(
      'books',
      book.toMap(),
      conflictAlgorithm:
          ConflictAlgorithm.replace, // Replaces if the book already exists
    );
  }

  // Read / Get All Books
  Future<List<BookModel>> getAllBooks() async {
    final db = await instance.database;
    final result = await db.query('books');

    return result.map((json) => BookModel.fromMap(json)).toList();
  }

  // Update Book Status or Info
  Future<int> updateBook(BookModel book) async {
    final db = await instance.database;
    return await db.update(
      'books',
      book.toMap(),
      where: 'id = ?',
      whereArgs: [book.id],
    );
  }

  // Delete Book
  Future<int> deleteBook(String id) async {
    final db = await instance.database;
    return await db.delete('books', where: 'id = ?', whereArgs: [id]);
  }

  // Close Database connection safely
  Future close() async {
    final db = _database;
    if (db != null) {
      await db.close();
    }
  }
}
