import 'dart:ffi';

import 'package:deyni/models/Creditor.dart';
import 'package:deyni/models/PaidCreditor%20.dart';
import 'package:deyni/models/user_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/advance.dart';
import '../models/paid.dart';

class DBHelper {
  static Database? _db;
  static const String dbName = 'cashadvance.db';
  static const String tableAdvence = 'advances';
  static const String tablePaid = 'paids';
  static const String tableUser = 'user';
  static const String tableCreditor = "Creditors";
  static const String tablePaidCreditor = "PaidCreditor";

  static var instance;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  initDB() async {
    String path = join(await getDatabasesPath(), dbName);
    return await openDatabase(path, version: 9, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE $tableAdvence(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          tel INTEGER,
          amount REAL,
          date TEXT,
          deadline TEXT,
          paid INTEGER
        )
      ''');

      await db.execute('''
        CREATE TABLE $tablePaid(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          fkidadvence INTEGER,
          tel INTEGER,
          amount REAL,
          date TEXT
        )
      ''');
      await db.execute('''
        CREATE TABLE Creditors(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          tel INTEGER,
          amount REAL,
          date TEXT,
          deadline TEXT,
         Paid INTEGER
        )
      ''');
      await db.execute('''
        CREATE TABLE PaidCreditor(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          fkidCreditor INTEGER,
          tel INTEGER,
          amount REAL,
          date TEXT
        )
      ''');
      await db.execute('''
      CREATE TABLE admins(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');
      await db.insert(
          'admins', {'email': 'admin@admin.com', 'password': 'admin123'});
    });
  }

  Future<int> insertAdvance(Advance advance) async {
    var dbClient = await db;
    return await dbClient.insert(tableAdvence, advance.toMap());
  }

  Future<int> insertPaid(Paid paid) async {
    var dbClient = await db;
    return await dbClient.insert(tablePaid, paid.toMap());
  }

  Future<int> insertPaidCreditor(PaidCreditor paid) async {
    var dbClient = await db;
    return await dbClient.insert(tablePaidCreditor, paid.toMap());
  }

  Future<List<Advance>> getAdvances() async {
    var dbClient = await db;
    List<Map<String, dynamic>> maps = await dbClient.query(
      tableAdvence,
    );
    return maps.map((e) => Advance.fromMap(e)).toList();
  }

  Future<List<Paid>> getPaids() async {
    var dbClient = await db;
    List<Map<String, dynamic>> maps = await dbClient.query(
      tablePaid,
    );
    return maps.map((e) => Paid.fromMap(e)).toList();
  }

  Future<List<PaidCreditor>> getPaidCreditors() async {
    var dbClient = await db;
    List<Map<String, dynamic>> maps = await dbClient.query(
      tablePaidCreditor,
    );
    return maps.map((e) => PaidCreditor.fromMap(e)).toList();
  }

  Future<Advance?> getAdvanceByTel(int tel) async {
    final dbClient = await db;

    final List<Map<String, dynamic>> maps = await dbClient.query(
      tableAdvence,
      where: 'paid = ? AND tel = ?',
      whereArgs: [0, tel],
      //limit: 1, // only fetch one
    );

    if (maps.isNotEmpty) {
      return Advance.fromMap(maps.first);
    }
    return null; // no unpaid advance found for this tel
  }

  Future<double> getTotalAmountByAdvence(int idsdvence) async {
    final dbClient = await db;
    final result = await dbClient.rawQuery(
        'SELECT SUM(amount) as total FROM $tablePaid WHERE  fkidadvence = $idsdvence');

    final total = result.first['total'] as num?;
    return (total ?? 0).toDouble();
  }

  Future<double> getTotalAmountByCreditor(int idCreditor) async {
    final dbClient = await db;
    final result = await dbClient.rawQuery(
        'SELECT SUM(amount) as total FROM PaidCreditor WHERE   fkidCreditor = $idCreditor');

    final total = result.first['total'] as num?;
    return (total ?? 0).toDouble();
  }

  Future<List<Advance>> getAdvancesPaid() async {
    var dbClient = await db;
    List<Map<String, dynamic>> maps = await dbClient.query(
      tableAdvence,
    );
    return maps.map((e) => Advance.fromMap(e)).toList();
  }

  Future<List<Creditor>> getCreditorsPaid() async {
    var dbClient = await db;
    List<Map<String, dynamic>> maps = await dbClient.query(
      tableCreditor,
    );
    return maps.map((e) => Creditor.fromMap(e)).toList();
  }

  Future<List<Advance>> getAdvancesNoPaid() async {
    var dbClient = await db;
    List<Map<String, dynamic>> maps =
        await dbClient.query(tableAdvence, where: 'paid = 0');
    return maps.map((e) => Advance.fromMap(e)).toList();
  }

  Future<List<Creditor>> getCredotorsNoPaid() async {
    var dbClient = await db;
    List<Map<String, dynamic>> maps =
        await dbClient.query(tableCreditor, where: 'Paid= 0');
    return maps.map((e) => Creditor.fromMap(e)).toList();
  }

  Future<List<Advance>> getAdvancesPaids() async {
    var dbClient = await db;
    List<Map<String, dynamic>> maps =
        await dbClient.query(tableAdvence, where: 'paid = 1');
    return maps.map((e) => Advance.fromMap(e)).toList();
  }

  Future<List<Creditor>> getCreditorsPaids() async {
    var dbClient = await db;
    List<Map<String, dynamic>> maps =
        await dbClient.query(tableCreditor, where: 'Paid = 1');
    return maps.map((e) => Creditor.fromMap(e)).toList();
  }

  Future<int> deleteAdvance(int id) async {
    var dbClient = await db;
    return await dbClient
        .delete(tableAdvence, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteCreditor(int id) async {
    var dbClient = await db;
    return await dbClient
        .delete(tableCreditor, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateAdvance(Advance advance) async {
    var dbClient = await db;
    return await dbClient.update(tableAdvence, advance.toMap(),
        where: 'id = ?', whereArgs: [advance.id]);
  }

  Future<int> updateCreditor(Creditor advance) async {
    var dbClient = await db;
    return await dbClient.update(tableCreditor, advance.toMap(),
        where: 'id = ?', whereArgs: [advance.id]);
  }

  Future<int> updateAdvancePaid(int id, int paid) async {
    final dbClient = await db;
    return await dbClient.update(
      tableAdvence,
      {'paid': paid}, // only update this column
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateACreditorPaid(int id, int paid) async {
    final dbClient = await db;
    return await dbClient.update(
      tableCreditor,
      {'paidCreditor': paid}, // only update this column
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<bool> existsPaid(int fkidadvence) async {
    var dbClient = await db;
    var result = await dbClient.query(
      tablePaid,
      where: 'fkidadvence = ?',
      whereArgs: [fkidadvence],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<bool> existsPaidCreditor(int fkidadvence) async {
    var dbClient = await db;
    var result = await dbClient.query(
      tablePaidCreditor,
      where: 'fkidCreditor  = ?',
      whereArgs: [fkidadvence],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<AdminModel?> getAdmin(String email, String password) async {
    final dba = await db;

    var res = await dba.query(
      "admins",
      where: "email = ? AND password = ?",
      whereArgs: [email, password],
    );

    if (res.isNotEmpty) {
      return AdminModel.fromMap(res.first);
    }
    return null;
  }

  Future<int> insertCreditor(Creditor Creditor) async {
    var dbClient = await db;
    return await dbClient.insert(tableCreditor, Creditor.toMap());
  }

  Future<List<Creditor>> getCreditor() async {
    var dbClient = await db;
    List<Map<String, dynamic>> maps = await dbClient.query(
      tableCreditor,
    );
    return maps.map((e) => Creditor.fromMap(e)).toList();
  }

  Future<Creditor?> getCredicorByTel(int tel) async {
    final dbClient = await db;

    final List<Map<String, dynamic>> maps = await dbClient.query(
      tableCreditor,
      where: 'paid = ? AND tel = ?',
      whereArgs: [0, tel],
      //limit: 1, // only fetch one
    );

    if (maps.isNotEmpty) {
      return Creditor.fromMap(maps.first);
    }
    return null; // no unpaid advance found for this tel
  }
}
