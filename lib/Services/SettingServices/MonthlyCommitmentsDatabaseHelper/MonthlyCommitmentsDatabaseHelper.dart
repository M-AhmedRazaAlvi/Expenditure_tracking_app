import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class MonthlyCommitmentsDbHelper {
  static final MonthlyCommitmentsDbHelper _instance = MonthlyCommitmentsDbHelper._internal();

  factory MonthlyCommitmentsDbHelper() => _instance;

  MonthlyCommitmentsDbHelper._internal();

  static Database? _db;

  Future<Database> get db async {
    _db ??= await initDb();
    return _db!;
  }

  Future<Database> initDb() async {
    final path = join(await getDatabasesPath(), 'monthly_commitments.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE monthly_commitments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            icon TEXT,
            day TEXT,
            amount TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertCommitments(MonthlyCommitmentsModel commitments) async {
    final dbClient = await db;
    return await dbClient.insert(
      'monthly_commitments',
      commitments.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace, // Optional: Prevent duplicate entries
    );
  }

  Future<List<MonthlyCommitmentsModel>> getCommitments() async {
    final dbClient = await db;
    final List<Map<String, dynamic>> maps = await dbClient.query('monthly_commitments');
    return maps.map((e) => MonthlyCommitmentsModel.fromMap(e)).toList();
  }

  Future<int> updateCommitments(MonthlyCommitmentsModel commitments) async {
    final dbClient = await db;
    return await dbClient.update(
      'monthly_commitments',
      commitments.toMap(),
      where: 'id = ?',
      whereArgs: [commitments.id],
    );
  }

  Future<int> deleteCommitments(int id) async {
    final dbClient = await db;
    return await dbClient.delete(
      'monthly_commitments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

class MonthlyCommitmentsModel {
  final int? id;
  final String name;
  final String icon;
  final String day;
  final String amount;

  MonthlyCommitmentsModel({
    this.id,
    required this.name,
    required this.icon,
    required this.day,
    required this.amount,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'day': day,
      'amount': amount,
    };
  }

  factory MonthlyCommitmentsModel.fromMap(Map<String, dynamic> map) {
    return MonthlyCommitmentsModel(
      id: map['id'] as int?,
      name: map['name'] ?? '',
      icon: map['icon'] ?? '',
      day: map['day'] ?? '',
      amount: map['amount'] ?? '',
    );
  }
}
