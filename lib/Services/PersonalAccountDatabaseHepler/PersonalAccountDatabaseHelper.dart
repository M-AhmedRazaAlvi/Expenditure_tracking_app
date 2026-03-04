import 'dart:async';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class PersonalAccountDatabaseHelper {
  static final PersonalAccountDatabaseHelper instance = PersonalAccountDatabaseHelper._init();
  static Database? _database;

  PersonalAccountDatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        personal_balance REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE savings_accounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT,
        amount REAL
      )
    ''');
  }

  Future<double> getPersonalBalance() async {
    final db = await instance.database;
    final result = await db.query('user_profile', limit: 1);

    if (result.isNotEmpty) {
      return result.first["personal_balance"] as double;
    } else {
      await db.insert('user_profile', {"personal_balance": 0.0});
      return 0.0;
    }
  }

  Future<void> updatePersonalBalance(double balance) async {
    final db = await instance.database;
    await db.update('user_profile', {"personal_balance": balance});
  }

  Future<void> updateSavingsBalance(String category, double balance) async {
    final db = await instance.database;
    await db.update(
      'savings_accounts',
      {"amount": balance},
      where: 'category = ?',
      whereArgs: [category],
    );
  }
}
