import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class ReminderDatabase {
  static final ReminderDatabase instance = ReminderDatabase._init();
  static Database? _database;

  ReminderDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('reminder.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE reminder(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      enabled INTEGER NOT NULL,
      hour INTEGER NOT NULL,
      minute INTEGER NOT NULL
    )
    ''');
  }

  Future<void> saveReminder(bool enabled, int hour, int minute) async {
    final db = await instance.database;

    final data = {
      'enabled': enabled ? 1 : 0,
      'hour': hour,
      'minute': minute,
    };

    final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM reminder'));
    if (count == 0) {
      await db.insert('reminder', data);
    } else {
      await db.update('reminder', data, where: 'id = ?', whereArgs: [1]);
    }
  }

  Future<Map<String, dynamic>?> getReminder() async {
    final db = await instance.database;
    final result = await db.query('reminder', where: 'id = ?', whereArgs: [1]);
    if (result.isNotEmpty) return result.first;
    return null;
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
