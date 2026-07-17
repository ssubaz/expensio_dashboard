import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/expense.dart';

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'expensio.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE expenses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            remote_id TEXT NOT NULL UNIQUE,
            product_name TEXT NOT NULL,
            price REAL NOT NULL,
            image_url TEXT NOT NULL,
            timestamp INTEGER NOT NULL,
            pending_sync INTEGER NOT NULL DEFAULT 1
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_expenses_timestamp ON expenses(timestamp)',
        );
        await db.execute(
          'CREATE INDEX idx_expenses_product_name ON expenses(product_name)',
        );
      },
    );
  }

  Future<void> insertExpensesBatch(List<Expense> expenses) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final expense in expenses) {
        await txn.insert(
          'expenses',
          expense.toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    });
  }

  Future<List<Expense>> getAllExpenses() async {
    final db = await database;
    final rows = await db.query('expenses', orderBy: 'timestamp DESC');
    return rows.map(Expense.fromMap).toList();
  }

  Future<List<Expense>> getExpensesInRange(DateTime start, DateTime end) async {
    final db = await database;
    final rows = await db.query(
      'expenses',
      where: 'timestamp >= ? AND timestamp <= ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'timestamp DESC',
    );
    return rows.map(Expense.fromMap).toList();
  }
}
