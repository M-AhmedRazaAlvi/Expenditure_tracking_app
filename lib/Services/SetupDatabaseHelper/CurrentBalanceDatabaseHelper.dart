import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class CurrentBalanceDatabaseHelper {
  static final CurrentBalanceDatabaseHelper _instance = CurrentBalanceDatabaseHelper._internal();

  factory CurrentBalanceDatabaseHelper() => _instance;

  CurrentBalanceDatabaseHelper._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'balance.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE balance (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            amount TEXT
          )
        ''');
      },
    );
  }

  Future<void> insertBalance(String amount) async {
    final db = await database;
    await db.insert(
      'balance',
      {'amount': amount},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getBalance() async {
    final db = await database;
    final result = await db.query('balance', limit: 1);
    if (result.isNotEmpty) {
      return result.first['amount'] as String;
    }
    return null;
  }

  Future<void> clearBalance() async {
    final db = await database;
    await db.delete('balance');
  }
}
