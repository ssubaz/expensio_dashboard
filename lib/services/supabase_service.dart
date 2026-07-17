import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/expense.dart';

class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();

  SupabaseClient get _client => Supabase.instance.client;

  Future<List<Expense>> fetchAllExpenses() async {
    final rows = await _client.from('expenses').select();
    return (rows as List)
        .map((row) => Expense.fromSupabaseMap(row as Map<String, dynamic>))
        .toList();
  }
}
