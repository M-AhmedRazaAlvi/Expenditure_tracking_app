import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class FundDatabaseHelper {
  static final FundDatabaseHelper _instance = FundDatabaseHelper._internal();
  static Database? _database;

  factory FundDatabaseHelper() {
    return _instance;
  }

  FundDatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = await getDatabasesPath();
    final dbPath = join(path, 'fund.db');

    return await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE fund_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            amount TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<void> insertOrUpdateFund(String amount) async {
    final db = await database;
    await db.insert(
      'fund_table',
      {'id': 1, 'amount': amount},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String> getFundValue() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query('fund_table', where: 'id = ?', whereArgs: [1]);

    if (result.isNotEmpty) {
      return result.first['amount'] as String;
    }
    return ""; // Return empty string if no data exists
  }

  Future<void> clearFund() async {
    final db = await database;
    await db.delete('fund_table');
  }
}
