import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class BalanceDatabaseHelper {
  static final BalanceDatabaseHelper _instance = BalanceDatabaseHelper._internal();

  factory BalanceDatabaseHelper() => _instance;

  BalanceDatabaseHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'income.db');

    return await openDatabase(
      path,
      version: 2, // bump to version 2
      onCreate: (db, version) async {
        // create income table
        await db.execute('''
        CREATE TABLE income (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          category TEXT,
          date TEXT,
          amount TEXT,
          notes TEXT,
          isRecurring INTEGER,
          recurringDay TEXT
        )
      ''');

        // create fixed_income table
        await db.execute('''
        CREATE TABLE fixed_income (
          id INTEGER PRIMARY KEY,
          amount TEXT
        )
      ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // create fixed_income table when upgrading from v1 to v2
          await db.execute('''
          CREATE TABLE fixed_income (
            id INTEGER PRIMARY KEY,
            amount TEXT
          )
        ''');
        }
      },
    );
  }

  Future<int> insertIncome(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('income', data);
  }

  Future<List<Map<String, dynamic>>> fetchAllIncome() async {
    final db = await database;
    return await db.query('income', orderBy: "date DESC");
  }

  Future<void> updateIncome(Map<String, dynamic> data) async {
    final db = await database;
    await db.update(
      'income',
      data,
      where: 'id = ?',
      whereArgs: [data['id']],
    );
  }

  Future<void> deleteIncome(int id) async {
    final db = await database;
    await db.delete(
      'income',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateIncomeAmount(int id, double newAmount) async {
    final db = await database;
    await db.update(
      'income',
      {'amount': newAmount.toString()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> saveFixedIncome(String amount) async {
    final db = await database;
    await db.insert(
      'fixed_income',
      {'id': 1, 'amount': amount},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String> getFixedIncome() async {
    final db = await database;
    final result = await db.query('fixed_income', where: 'id = ?', whereArgs: [1]);
    if (result.isNotEmpty) {
      return result.first['amount'] as String;
    }
    return '0';
  }
}
