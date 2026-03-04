import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:expenditure_tracking_app/Utils/Globals.dart' as globals;

class SqliteHelperFunction {
  static bool _isInitialized = false;

  // Initialize the database
  Future<bool> initializeDatabase({required List? createBDList}) async {
    if (_isInitialized) return true;
    try {
      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/expenditure_app_data.db';

      globals.database = await openDatabase(
        path,
        version: 1,
        onCreate: (db, version) async {
          for (int i = 0; i < createBDList!.length; i++) {
            await db.execute(
              'CREATE TABLE ${createBDList[i]} (id INTEGER PRIMARY KEY, data TEXT)',
            );
          }
        },
      );

      debugPrint("Base: ${globals.database}");
      _isInitialized = true;
      return true;
    } catch (e) {
      throw Exception("Database initialization failed: $e");
    }
  }

  // Fetch all data from the table
  Future<List<Map<String, dynamic>>> getData({required String dataBaseKey}) async {
    if (globals.database == null) {
      throw Exception('Database is not initialized');
    }
    return await globals.database!.query(dataBaseKey);
  }

  // Add a new record
  Future<void> addData({required String dataBaseKey, required dynamic bodyData}) async {
    if (globals.database == null) {
      throw Exception('Database is not initialized');
    }
    await globals.database!.insert(dataBaseKey, bodyData);
  }

  // Update an existing record
  Future<void> updateData(
      {required String dataBaseKey, required int id, required Map<String, dynamic> bodyData}) async {
    if (globals.database == null) {
      throw Exception('Database is not initialized');
    }
    await globals.database!.update(
      dataBaseKey,
      bodyData,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete a record
  Future<void> deleteData({required String dataBaseKey, int? id}) async {
    if (globals.database == null) {
      throw Exception('Database is not initialized');
    }
    await globals.database!.delete(
      dataBaseKey,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
