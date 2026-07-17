import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/expense.dart';
import '../repositories/expense_repository.dart';
import '../services/sync_service.dart';
import '../widgets/expense_list_tile.dart';
import '../widgets/monthly_report_view.dart';
import '../widgets/monthly_total_card.dart';

enum _DateFilter { thisMonth, last30Days, custom, all }

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _searchQuery = '';
  _DateFilter _filter = _DateFilter.all;
  DateTimeRange? _customRange;

  @override
  void initState() {
    super.initState();
    context.read<ExpenseRepository>().loadExpenses();
  }

  Future<void> _syncNow() async {
    final fetched = await SyncService.instance.pullFromRemote();
    if (!mounted) return;
    await context.read<ExpenseRepository>().loadExpenses();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Pulled $fetched new record(s)')),
    );
  }

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      initialDateRange: _customRange,
    );
    if (range != null) {
      setState(() {
        _customRange = range;
        _filter = _DateFilter.custom;
      });
    }
  }

  List<Expense> _applyFilters(List<Expense> expenses) {
    var filtered = expenses;

    final now = DateTime.now();
    switch (_filter) {
      case _DateFilter.thisMonth:
        final start = DateTime(now.year, now.month, 1);
        filtered = filtered.where((e) => !e.timestamp.isBefore(start)).toList();
        break;
      case _DateFilter.last30Days:
        final start = now.subtract(const Duration(days: 30));
        filtered = filtered.where((e) => !e.timestamp.isBefore(start)).toList();
        break;
      case _DateFilter.custom:
        if (_customRange != null) {
          final start = _customRange!.start;
          final end = _customRange!.end.add(const Duration(days: 1));
          filtered = filtered
              .where((e) => !e.timestamp.isBefore(start) && e.timestamp.isBefore(end))
              .toList();
        }
        break;
      case _DateFilter.all:
        break;
    }

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered =
          filtered.where((e) => e.productName.toLowerCase().contains(query)).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Dashboard'),
          actions: [
            IconButton(
              icon: const Icon(Icons.sync),
              tooltip: 'Sync now',
              onPressed: _syncNow,
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'List'),
              Tab(text: 'Monthly Report'),
            ],
          ),
        ),
        body: Consumer<ExpenseRepository>(
          builder: (context, repo, _) {
            final filtered = _applyFilters(repo.expenses);
            return TabBarView(
              children: [
                Column(
                  children: [
                    MonthlyTotalCard(total: repo.totalForCurrentMonth()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Search by product name',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) => setState(() => _searchQuery = value),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('All'),
                            selected: _filter == _DateFilter.all,
                            onSelected: (_) => setState(() => _filter = _DateFilter.all),
                          ),
                          ChoiceChip(
                            label: const Text('This month'),
                            selected: _filter == _DateFilter.thisMonth,
                            onSelected: (_) =>
                                setState(() => _filter = _DateFilter.thisMonth),
                          ),
                          ChoiceChip(
                            label: const Text('Last 30 days'),
                            selected: _filter == _DateFilter.last30Days,
                            onSelected: (_) =>
                                setState(() => _filter = _DateFilter.last30Days),
                          ),
                          ChoiceChip(
                            label: const Text('Custom range'),
                            selected: _filter == _DateFilter.custom,
                            onSelected: (_) => _pickCustomRange(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(child: Text('No expenses found.'))
                          : ListView.builder(
                              itemCount: filtered.length,
                              itemBuilder: (context, index) =>
                                  ExpenseListTile(expense: filtered[index]),
                            ),
                    ),
                  ],
                ),
                MonthlyReportView(monthlyTotals: repo.monthlyTotals()),
              ],
            );
          },
        ),
      ),
    );
  }
}
