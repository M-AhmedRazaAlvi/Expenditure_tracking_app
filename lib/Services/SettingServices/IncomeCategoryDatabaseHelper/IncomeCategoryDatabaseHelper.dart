import 'dart:async';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class IncomeCategoryDatabaseHelper {
  static final IncomeCategoryDatabaseHelper _instance = IncomeCategoryDatabaseHelper._internal();

  factory IncomeCategoryDatabaseHelper() => _instance;

  IncomeCategoryDatabaseHelper._internal();

  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  Future<Database> initDb() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'income_categories.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE categories(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT
          )
        ''');
      },
    );
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    final dbClient = await db;
    return await dbClient.query('categories');
  }

  Future<void> insertCategory(String name) async {
    final dbClient = await db;
    await dbClient.insert('categories', {'name': name});
  }

  Future<void> deleteCategory(int id) async {
    final dbClient = await db;
    await dbClient.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateCategory(int id, String newName) async {
    final dbClient = await db;
    await dbClient.update(
      'categories',
      {'name': newName},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
