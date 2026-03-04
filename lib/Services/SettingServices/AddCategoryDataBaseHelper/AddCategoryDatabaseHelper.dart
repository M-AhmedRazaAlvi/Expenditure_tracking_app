import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AddCategoryDatabaseHelper {
  static Database? _db;

  static const String dbName = 'expense_manager.db';
  static const String categoryTable = 'categories';
  static const String subcategoryTable = 'subcategories';

  // Get DB
  static Future<Database> getDb() async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  // Init DB with category and subcategory tables
  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, dbName);

    return openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE $categoryTable (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          icon TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE $subcategoryTable (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          categoryId INTEGER NOT NULL,
          name TEXT NOT NULL,
          status TEXT NOT NULL,
          FOREIGN KEY(categoryId) REFERENCES $categoryTable(id) ON DELETE CASCADE
        )
      ''');
    });
  }

  // ---------------------------- Category ----------------------------

  static Future<int> insertCategory(String title, String icon) async {
    final db = await getDb();
    return await db.insert(categoryTable, {'title': title, 'icon': icon});
  }

  static Future<List<Map<String, dynamic>>> fetchCategories() async {
    final db = await getDb();
    final categories = await db.query(categoryTable);

    List<Map<String, dynamic>> result = [];

    for (var cat in categories) {
      List<Map<String, dynamic>> subcategories = [];

      final categoryId = cat['id'];
      if (categoryId is int) {
        subcategories = await fetchSubcategories(categoryId);
      }

      result.add({
        "id": cat['id'],
        "title": cat['title'],
        "icon": cat['icon'],
        "subcategories": subcategories,
      });
    }

    return result;
  }

  static Future<void> deleteCategory(int categoryId) async {
    final db = await getDb();
    await db.delete(subcategoryTable, where: 'categoryId = ?', whereArgs: [categoryId]);
    await db.delete(categoryTable, where: 'id = ?', whereArgs: [categoryId]);
  }

  static Future<void> updateCategory(int categoryId, String newTitle, String newIcon) async {
    final db = await getDb();
    await db.update(
      categoryTable,
      {'title': newTitle, 'icon': newIcon},
      where: 'id = ?',
      whereArgs: [categoryId],
    );
  }

  // -------------------------- Subcategory --------------------------

  static Future<void> insertSubcategory(int categoryId, String name, String status) async {
    final db = await getDb();
    await db.insert(subcategoryTable, {
      'categoryId': categoryId,
      'name': name,
      'status': status,
    });
  }

  static Future<List<Map<String, dynamic>>> fetchSubcategories(int categoryId) async {
    final db = await getDb();
    return await db.query(
      subcategoryTable,
      where: 'categoryId = ?',
      whereArgs: [categoryId],
    );
  }

  static Future<void> updateSubcategory(int subcategoryId, String newName, String newStatus) async {
    final db = await getDb();
    await db.update(
      subcategoryTable,
      {
        'name': newName,
        'status': newStatus,
      },
      where: 'id = ?',
      whereArgs: [subcategoryId],
    );
  }

  static Future<void> deleteSubcategory(int subcategoryId) async {
    final db = await getDb();
    await db.delete(
      subcategoryTable,
      where: 'id = ?',
      whereArgs: [subcategoryId],
    );
  }
}
