import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBService {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'ideas.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE ideas(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            content TEXT,
            createdAt TEXT
          )
        ''');
      },
    );
  }

  Future<void> insertIdea(String content) async {
    final dbClient = await db;

    await dbClient.insert('ideas', {
      'content': content,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getIdeas() async {
    final dbClient = await db;
    return await dbClient.query('ideas', orderBy: 'id DESC');
  }
}
