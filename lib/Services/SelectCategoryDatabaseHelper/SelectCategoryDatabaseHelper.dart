import 'dart:async';

import 'package:expenditure_tracking_app/Utils/Constant/AssetImages.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class SelectCategoryDatabaseHelper {
  static final SelectCategoryDatabaseHelper _instance = SelectCategoryDatabaseHelper._internal();

  factory SelectCategoryDatabaseHelper() => _instance;
  static Database? _database;

  SelectCategoryDatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'categories.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE,
            icon TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertCategory(String name, String icon) async {
    final db = await database;
    return await db.insert('categories', {'name': name, 'icon': icon}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    final db = await database;
    return await db.query('categories');
  }

  Future<int> updateCategory(String name, String newIcon) async {
    final db = await database;
    return await db.update('categories', {'icon': newIcon}, where: 'name = ?', whereArgs: [name]);
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> saveCategories() async {
    List<Map<String, dynamic>> existingCategories = await getCategories();

    List<Map<String, dynamic>> categories = [
      {"name": "Housing", "icon": AssetsImages.tickets},
      {"name": "Food", "icon": AssetsImages.food},
      {"name": "Transportation", "icon": AssetsImages.car},
      {"name": "Health", "icon": AssetsImages.heartIcon},
      {"name": "Services", "icon": AssetsImages.serviceIcon},
      {"name": "Religious", "icon": AssetsImages.starMoon},
      {"name": "Personal", "icon": AssetsImages.personIcon},
      {"name": "Entertainment", "icon": AssetsImages.toys1},
      {"name": "Arts & Media", "icon": AssetsImages.teleIcon},
      {"name": "Appearance", "icon": AssetsImages.tips},
      {"name": "Technology", "icon": AssetsImages.techIcon},
      {"name": "Education & Work", "icon": AssetsImages.bookIcon},
      {"name": "Occasions", "icon": AssetsImages.tips},
      {"name": "Family", "icon": AssetsImages.familyIcon},
    ];

    for (var category in categories) {
      var existingCategory = existingCategories.firstWhere(
        (cat) => cat["name"] == category["name"],
        orElse: () => {},
      );

      if (existingCategory.isNotEmpty) {
        if (existingCategory["icon"] != category["icon"]) {
          await updateCategory(category["name"], category["icon"]);
        }
      } else {
        await insertCategory(category["name"], category["icon"]);
      }
    }
  }
}
