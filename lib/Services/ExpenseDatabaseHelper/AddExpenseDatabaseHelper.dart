import 'dart:async';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../Model/ExpenseModel/AddExpenseModel.dart';

class AddExpenseDatabaseHelper {
  static final AddExpenseDatabaseHelper _instance = AddExpenseDatabaseHelper._internal();

  factory AddExpenseDatabaseHelper() => _instance;

  static Database? _database;

  AddExpenseDatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = await getDatabasesPath();
    final dbPath = join(path, 'add_expenses.db');

    return await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE add_expenses(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category TEXT,
            subcategory TEXT,
            iconPath TEXT, 
            amount REAL,
            date TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertExpense(AddExpenseModel expense) async {
    final db = await database;
    return await db.insert('add_expenses', expense.toMap());
  }

  Future<List<AddExpenseModel>> getExpenses() async {
    final db = await database;
    final result = await db.query('add_expenses', orderBy: 'date DESC');
    return result.map((e) => AddExpenseModel.fromMap(e)).toList();
  }

  Future<int> updateExpense(int id, AddExpenseModel updatedExpense) async {
    final db = await database;
    return await db.update(
      'add_expenses',
      updatedExpense.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteExpense(int id) async {
    final db = await database;
    return await db.delete('add_expenses', where: 'id = ?', whereArgs: [id]);
  }
}
