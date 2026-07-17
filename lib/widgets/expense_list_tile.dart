import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/expense.dart';

class ExpenseListTile extends StatelessWidget {
  final Expense expense;

  const ExpenseListTile({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '₹');
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.network(
          expense.imageUrl,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            width: 48,
            height: 48,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: const Icon(Icons.image_not_supported_outlined),
          ),
        ),
      ),
      title: Text(expense.productName),
      subtitle: Text(dateFormat.format(expense.timestamp)),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            currency.format(expense.price),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          if (expense.pendingSync)
            const Icon(Icons.sync, size: 14, color: Colors.orange),
        ],
      ),
    );
  }
}
