import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MonthlyReportView extends StatelessWidget {
  final Map<String, double> monthlyTotals;

  const MonthlyReportView({super.key, required this.monthlyTotals});

  @override
  Widget build(BuildContext context) {
    if (monthlyTotals.isEmpty) {
      return const Center(child: Text('No expenses recorded yet.'));
    }

    final currency = NumberFormat.currency(symbol: '₹');
    final keys = monthlyTotals.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView.builder(
      itemCount: keys.length,
      itemBuilder: (context, index) {
        final key = keys[index];
        final date = DateFormat('yyyy-MM').parse(key);
        final label = DateFormat('MMMM yyyy').format(date);
        return ListTile(
          leading: const Icon(Icons.calendar_month_outlined),
          title: Text(label),
          trailing: Text(
            currency.format(monthlyTotals[key]),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        );
      },
    );
  }
}
