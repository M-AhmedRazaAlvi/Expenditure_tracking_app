import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class IncomeDatabaseHelper {
  static final IncomeDatabaseHelper _instance = IncomeDatabaseHelper._internal();
  static Database? _database;

  factory IncomeDatabaseHelper() {
    return _instance;
  }

  IncomeDatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = await getDatabasesPath();
    final dbPath = join(path, 'income_sources.db');

    return await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE income_sources (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            date TEXT,
            amount REAL
          )
        ''');
      },
    );
  }

  Future<int> addIncomeSource(Map<String, dynamic> income) async {
    final db = await database;
    return await db.insert('income_sources', income);
  }

  Future<List<Map<String, dynamic>>> getIncomeSources() async {
    final db = await database;
    return await db.query('income_sources');
  }

  Future<void> deleteAllIncomeSources() async {
    final db = await database;
    await db.delete('income_sources');
  }

  Future<double> getAllIncomeSources() async {
    final db = await database;
    final result = await db.rawQuery('SELECT SUM(amount) as total FROM income_sources');
    return result.first['total'] == null ? 0.0 : (result.first['total'] as num).toDouble();
  }
}
