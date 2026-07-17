import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../db/db_helper.dart';
import '../services/csv_service.dart';

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  DateTimeRange? _range;
  bool _isExporting = false;

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      initialDateRange: _range,
    );
    if (range != null) setState(() => _range = range);
  }

  Future<void> _export() async {
    if (_range == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pick a date range first')),
      );
      return;
    }

    setState(() => _isExporting = true);
    try {
      final start = _range!.start;
      final end = _range!.end.add(const Duration(days: 1));
      final expenses = await DbHelper.instance.getExpensesInRange(start, end);

      final csvString = CsvService.instance.buildCsv(expenses);
      final dir = await getTemporaryDirectory();
      final startLabel = start.toIso8601String().split('T').first;
      final endLabel = end.toIso8601String().split('T').first;
      final file = File('${dir.path}/expensio_export_${startLabel}_$endLabel.csv');
      await file.writeAsString(csvString);

      await Share.shareXFiles([XFile(file.path)], subject: 'Expensio export');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Export failed: $e')));
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Export')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _range == null
                  ? 'No date range selected'
                  : '${_range!.start.toLocal().toIso8601String().split('T').first} '
                    'to ${_range!.end.toLocal().toIso8601String().split('T').first}',
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _pickRange,
              icon: const Icon(Icons.date_range),
              label: const Text('Pick date range'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isExporting ? null : _export,
              icon: const Icon(Icons.file_download_outlined),
              label: Text(_isExporting ? 'Exporting...' : 'Export CSV'),
            ),
          ],
        ),
      ),
    );
  }
}
