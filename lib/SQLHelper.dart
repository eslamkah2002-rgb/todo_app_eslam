import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class SQLHelper {
  static Database? _db;

  static Future<Database> get database async {
    _db ??= await initDB();
    return _db!;
  }

  static Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'tasks.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            description TEXT,
            isComplete INTEGER
          )
        ''');
      },
    );
  }

  // CREATE
  static Future<void> insertTask(String title, String description) async {
    final db = await database;
    await db.insert('tasks', {
      'title': title,
      'description': description,
      'isComplete': 0,
    });
  }

  // READ (FILTER)
  static Future<List<Map<String, dynamic>>> getTasks(String filter) async {
    final db = await database;

    if (filter == 'completed') {
      return db.query('tasks', where: 'isComplete = 1');
    } else if (filter == 'uncompleted') {
      return db.query('tasks', where: 'isComplete = 0');
    }

    return db.query('tasks', orderBy: 'id DESC');
  }

  // UPDATE
  static Future<void> updateTask(
      int id, String title, String description, int status) async {
    final db = await database;
    await db.update(
      'tasks',
      {
        'title': title,
        'description': description,
        'isComplete': status,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE
  static Future<void> deleteTask(int id) async {
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  // delete all completed
  static Future<void> clearCompletedTasks() async {
    final db = await database;
    await db.delete('tasks', where: 'isComplete = 1');
  }
}
