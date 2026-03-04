import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class RecurringIncomeDbHelper {
  static final RecurringIncomeDbHelper _instance = RecurringIncomeDbHelper._internal();

  factory RecurringIncomeDbHelper() => _instance;

  RecurringIncomeDbHelper._internal();

  static Database? _db;

  Future<Database> get db async {
    _db ??= await initDb();
    return _db!;
  }

  Future<Database> initDb() async {
    final path = join(await getDatabasesPath(), 'recurring_income.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE recurring_income (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            icon TEXT,
            day TEXT,
            amount TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertIncome(RecurringIncomeModel income) async {
    final dbClient = await db;
    return await dbClient.insert('recurring_income', income.toMap());
  }

  Future<List<RecurringIncomeModel>> getIncomes() async {
    final dbClient = await db;
    final maps = await dbClient.query('recurring_income');
    return maps.map((e) => RecurringIncomeModel.fromMap(e)).toList();
  }

  Future<int> updateIncome(RecurringIncomeModel income) async {
    final dbClient = await db;
    return await dbClient.update(
      'recurring_income',
      income.toMap(),
      where: 'id = ?',
      whereArgs: [income.id],
    );
  }

  Future<int> deleteIncome(int id) async {
    final dbClient = await db;
    return await dbClient.delete('recurring_income', where: 'id = ?', whereArgs: [id]);
  }
}

class RecurringIncomeModel {
  final int? id;
  final String name;
  final String icon;
  final String day;
  final String amount;

  RecurringIncomeModel({
    this.id,
    required this.name,
    required this.icon,
    required this.day,
    required this.amount,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'icon': icon,
      'day': day,
      'amount': amount,
    };
  }

  factory RecurringIncomeModel.fromMap(Map<String, dynamic> map) {
    return RecurringIncomeModel(
      id: map['id'],
      name: map['name'],
      icon: map['icon'],
      day: map['day'],
      amount: map['amount'],
    );
  }
}
