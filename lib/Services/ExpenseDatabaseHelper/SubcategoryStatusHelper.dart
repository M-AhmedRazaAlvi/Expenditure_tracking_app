import 'package:sqflite/sqflite.dart';

class SubcategoryStatusHelper {
  static Future<String?> getSubcategoryStatus(String category, String subcategory) async {
    final dbPath = await getDatabasesPath();
    final db = await openDatabase('$dbPath/expense_manager.db');
    final catResult = await db.query(
      'categories',
      where: 'title = ?',
      whereArgs: [category],
      limit: 1,
    );
    if (catResult.isEmpty) return null;
    final categoryId = catResult.first['id'];
    final subResult = await db.query(
      'subcategories',
      where: 'categoryId = ? AND name = ?',
      whereArgs: [categoryId, subcategory],
      limit: 1,
    );
    if (subResult.isEmpty) return null;
    return subResult.first['status'] as String?;
  }
}
