import 'package:sqflite/sqflite.dart';

class BudgetItemDatabaseHelper {
  static final BudgetItemDatabaseHelper _instance = BudgetItemDatabaseHelper._internal();

  factory BudgetItemDatabaseHelper() => _instance;

  BudgetItemDatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final path = '${await getDatabasesPath()}/budget_items.db';

    return await openDatabase(
      path,
      version: 2, // ✅ Updated version to trigger onUpgrade
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE budget_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category TEXT,
            subcategory TEXT,
            amount REAL,
            totalAmount REAL,
            groupId INTEGER,
            groupName TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // ✅ Add groupName column if upgrading from version 1
          await db.execute('ALTER TABLE budget_items ADD COLUMN groupName TEXT');
        }
      },
    );
  }

  Future<int> insertItem(BudgetItemModel item) async {
    final db = await database;
    return await db.insert('budget_items', item.toMap());
  }

  Future<List<BudgetItemModel>> getAllItems() async {
    final db = await database;
    final result = await db.query('budget_items');
    return result.map((json) => BudgetItemModel.fromMap(json)).toList();
  }

  Future<void> deleteAllItems() async {
    final db = await database;
    await db.delete('budget_items');
  }

  Future<void> deleteDatabaseFile() async {
    final path = '${await getDatabasesPath()}/budget_items.db';
    await deleteDatabase(path);
  }

  Future<int> deleteItem(int id) async {
    final db = await database;
    return await db.delete(
      'budget_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateItem(BudgetItemModel item) async {
    final db = await database;
    return await db.update(
      'budget_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<BudgetItemModel?> getItemById(int id) async {
    final db = await database;
    final result = await db.query(
      'budget_items',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return BudgetItemModel.fromMap(result.first);
    }
    return null;
  }
}

Future<void> resetDatabase() async {
  final path = '${await getDatabasesPath()}/budget_items.db';
  await deleteDatabase(path);
}

class BudgetItemModel {
  final int? id;
  final String groupName;
  final String subcategory;
  final double amount;
  final double totalAmount;
  final int groupId;
  final String category;

  BudgetItemModel({
    this.id,
    required this.groupName,
    required this.subcategory,
    required this.amount,
    required this.totalAmount,
    required this.groupId,
    required this.category,
  });

  // When reading from DB
  factory BudgetItemModel.fromMap(Map<String, dynamic> map) {
    return BudgetItemModel(
      id: map['id'],
      groupName: map['groupName'],
      subcategory: map['subcategory'],
      amount: map['amount'],
      totalAmount: map['totalAmount'],
      groupId: map['groupId'],
      category: map['category'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'groupName': groupName,
      'subcategory': subcategory,
      'amount': amount,
      'totalAmount': totalAmount,
      'groupId': groupId,
      'category': category,
    };
  }

  BudgetItemModel copyWith({
    int? id,
    String? groupName,
    String? subcategory,
    double? amount,
    double? totalAmount,
    int? groupId,
    String? category,
  }) {
    return BudgetItemModel(
      id: id ?? this.id,
      groupName: groupName ?? this.groupName,
      subcategory: subcategory ?? this.subcategory,
      amount: amount ?? this.amount,
      totalAmount: totalAmount ?? this.totalAmount,
      groupId: groupId ?? this.groupId,
      category: category ?? this.category,
    );
  }
}
