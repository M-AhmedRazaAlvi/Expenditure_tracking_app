import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class NumberFormatDatabase {
  static final NumberFormatDatabase instance = NumberFormatDatabase._init();
  static Database? _database;

  NumberFormatDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('number_format.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE number_format (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      selectedIndex INTEGER NOT NULL
    )
    ''');
  }

  Future<void> saveFormat(int index) async {
    final db = await instance.database;
    await db.delete("number_format"); // ek hi value rakhni hai
    await db.insert("number_format", {"selectedIndex": index});
  }

  Future<int?> getSavedFormat() async {
    final db = await instance.database;
    final maps = await db.query("number_format", limit: 1);
    if (maps.isNotEmpty) {
      return maps.first["selectedIndex"] as int;
    }
    return null;
  }
}
