import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class SavingsDatabaseHelper {
  static final SavingsDatabaseHelper _instance = SavingsDatabaseHelper._internal();

  factory SavingsDatabaseHelper() => _instance;

  SavingsDatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'savings.db');
    return await openDatabase(
      path,
      version: 2, // <- bump version
      onCreate: (db, version) {
        return db.execute('''
        CREATE TABLE savings(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT,
          currentAmount REAL,
          goalAmount REAL,
          startDate TEXT,
          endDate TEXT,
          installmentAmount REAL,
          installmentDay TEXT,
          reminder INTEGER,
          autoTransfer INTEGER,
          hasDeadline INTEGER
        )
      ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE savings ADD COLUMN installmentAmount REAL');
          await db.execute('ALTER TABLE savings ADD COLUMN installmentDay TEXT');
          await db.execute('ALTER TABLE savings ADD COLUMN reminder INTEGER');
          await db.execute('ALTER TABLE savings ADD COLUMN autoTransfer INTEGER');
          await db.execute('ALTER TABLE savings ADD COLUMN hasDeadline INTEGER');
        }
      },
    );
  }

  Future<int> insertSaving(Map<String, dynamic> saving) async {
    final db = await database;
    return await db.insert('savings', saving);
  }

  Future<List<Map<String, dynamic>>> getSavings() async {
    final db = await database;
    return await db.query('savings');
  }

  Future<void> deleteAllSavings() async {
    final db = await database;
    await db.delete('savings');
  }

  Future<int> updateSaving(int id, Map<String, dynamic> updatedData) async {
    final db = await database;
    return await db.update('savings', updatedData, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteSaving(int id) async {
    final db = await database;
    return await db.delete('savings', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateSavingAmount(int savingId, double amount) async {
    final db = await database;
    List<Map<String, dynamic>> savingList = await db.query('savings', where: 'id = ?', whereArgs: [savingId]);
    if (savingList.isNotEmpty) {
      double currentAmount = savingList.first['currentAmount'] ?? 0.0;
      double updatedAmount = currentAmount + amount;
      await db.update(
        'savings',
        {'currentAmount': updatedAmount},
        where: 'id = ?',
        whereArgs: [savingId],
      );
    }
  }
}
