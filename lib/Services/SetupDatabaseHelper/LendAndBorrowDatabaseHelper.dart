import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class LendAndBorrowDatabaseHelper {
  static final LendAndBorrowDatabaseHelper _instance = LendAndBorrowDatabaseHelper._internal();
  static Database? _database;

  factory LendAndBorrowDatabaseHelper() => _instance;

  LendAndBorrowDatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'transactions.db');
    return await openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await _createTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute("ALTER TABLE transactions ADD COLUMN amountPaid REAL DEFAULT 0");
          await db.execute("ALTER TABLE transactions ADD COLUMN totalAmount REAL");
        }
        if (oldVersion < 3) {
          await db.execute("ALTER TABLE transactions ADD COLUMN currency TEXT DEFAULT 'USD'");
          await db.execute("ALTER TABLE transactions ADD COLUMN notes TEXT");
        }
      },
    );
  }

  Future<void> _createTable(Database db) async {
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT,                  -- 'lend' or 'borrow'
        name TEXT,
        amount REAL,
        amountPaid REAL DEFAULT 0,   -- Amount paid so far
        totalAmount REAL,            -- Total amount owed
        start_date TEXT,
        due_date TEXT,
        installment INTEGER DEFAULT 0, -- 0 = false, 1 = true
        installment_amount REAL,
        selected_day TEXT,
        reminder INTEGER DEFAULT 0,  -- 0 = false, 1 = true
        auto_transfer INTEGER DEFAULT 0, -- 0 = false, 1 = true
        currency TEXT DEFAULT 'USD', -- Currency type
        notes TEXT                   -- Additional notes
      )
    ''');
  }

  /// Insert a new transaction (Lend/Borrow)
  Future<int> insertTransaction(Map<String, dynamic> transaction) async {
    final db = await database;
    return await db.insert('transactions', transaction, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Retrieve all transactions from the database
  Future<List<Map<String, dynamic>>> getAllTransactions() async {
    final db = await database;
    return await db.query('transactions', orderBy: 'due_date ASC');
  }

  /// Retrieve transactions based on type ('lend' or 'borrow')
  Future<List<Map<String, dynamic>>> getTransactionsByType(String type) async {
    final db = await database;
    return await db.query('transactions', where: 'type = ?', whereArgs: [type], orderBy: 'due_date ASC');
  }

  Future<int> deleteAllTransactions() async {
    final db = await database;
    return await db.delete('transactions');
  }

  Future<int> updateInstallmentAmount(int id, double newInstallmentAmount) async {
    final db = await database;
    return await db.update(
      'transactions',
      {'installment_amount': newInstallmentAmount},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteTransaction(int id) async {
    final db = await database;
    await db.delete(
      'transactions', // Assuming your table name is 'transactions'
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
