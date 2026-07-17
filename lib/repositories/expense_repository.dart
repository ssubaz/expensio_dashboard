import 'package:flutter/foundation.dart';

import '../db/db_helper.dart';
import '../models/expense.dart';

class ExpenseRepository extends ChangeNotifier {
  List<Expense> _expenses = [];
  bool _loading = false;

  List<Expense> get expenses => List.unmodifiable(_expenses);
  bool get loading => _loading;

  Future<void> loadExpenses() async {
    _loading = true;
    notifyListeners();
    _expenses = await DbHelper.instance.getAllExpenses();
    _loading = false;
    notifyListeners();
  }

  double totalForCurrentMonth() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 1);
    return _expenses
        .where((e) => !e.timestamp.isBefore(start) && e.timestamp.isBefore(end))
        .fold(0.0, (sum, e) => sum + e.price);
  }

  Map<String, double> monthlyTotals() {
    final totals = <String, double>{};
    for (final e in _expenses) {
      final key =
          '${e.timestamp.year.toString().padLeft(4, '0')}-${e.timestamp.month.toString().padLeft(2, '0')}';
      totals[key] = (totals[key] ?? 0) + e.price;
    }
    return totals;
  }
}
