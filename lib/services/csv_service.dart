import 'package:csv/csv.dart';

import '../models/expense.dart';

class CsvService {
  CsvService._();
  static final CsvService instance = CsvService._();

  static const _header = ['product_name', 'price', 'image_url', 'timestamp'];

  String buildCsv(List<Expense> expenses) {
    final rows = <List<dynamic>>[
      _header,
      for (final expense in expenses) expense.toCsvRow(),
    ];
    return const ListToCsvConverter().convert(rows);
  }
}
