import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class BudgetGroupDatabaseHelper {
  static final BudgetGroupDatabaseHelper _instance = BudgetGroupDatabaseHelper._internal();

  factory BudgetGroupDatabaseHelper() => _instance;

  BudgetGroupDatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'budget_groups.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE groups (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertGroup(BudgetGroupModel group) async {
    final db = await database;
    return await db.insert('groups', group.toMap());
  }

  Future<List<BudgetGroupModel>> getGroups() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('groups');
    return maps.map((map) => BudgetGroupModel.fromMap(map)).toList();
  }
}

class BudgetGroupModel {
  int? id;
  final String name;

  BudgetGroupModel({this.id, required this.name});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
    };
  }

  factory BudgetGroupModel.fromMap(Map<String, dynamic> map) {
    return BudgetGroupModel(
      id: map['id'],
      name: map['name'],
    );
  }
}
