import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/app_config.dart';
import 'repositories/expense_repository.dart';
import 'screens/home_screen.dart';
import 'services/sync_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // .env missing — AppConfig getters will throw when actually used.
  }

  try {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
  } catch (_) {
    // Placeholder credentials or no network — local-only mode still works.
  }

  runApp(const ExpensioViewerApp());
}

class ExpensioViewerApp extends StatefulWidget {
  const ExpensioViewerApp({super.key});

  @override
  State<ExpensioViewerApp> createState() => _ExpensioViewerAppState();
}

class _ExpensioViewerAppState extends State<ExpensioViewerApp> {
  late final ExpenseRepository _repository;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  bool _wasOffline = false;

  @override
  void initState() {
    super.initState();
    _repository = ExpenseRepository();
    _repository.loadExpenses();
    unawaited(_startupSync());

    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      final offline = results.every((r) => r == ConnectivityResult.none);
      if (_wasOffline && !offline) {
        unawaited(_startupSync());
      }
      _wasOffline = offline;
    });
  }

  Future<void> _startupSync() async {
    // This app is read-only (no Add/Import), so it only ever pulls from Supabase.
    await SyncService.instance.pullFromRemote();
    await _repository.loadExpenses();
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _repository,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Expensio Viewer',
        theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
        home: const HomeScreen(),
      ),
    );
  }
}
