import '../db/db_helper.dart';
import 'supabase_service.dart';

class SyncService {
  SyncService._();
  static final SyncService instance = SyncService._();

  /// Fetches all remote records and inserts any not already present locally
  /// (matched by remote_id). This app is read-only, so this is the only sync path.
  Future<int> pullFromRemote() async {
    try {
      final remote = await SupabaseService.instance.fetchAllExpenses();
      if (remote.isEmpty) return 0;
      final local = await DbHelper.instance.getAllExpenses();
      final localRemoteIds = local.map((e) => e.remoteId).toSet();
      final missing = remote.where((e) => !localRemoteIds.contains(e.remoteId)).toList();
      if (missing.isEmpty) return 0;
      await DbHelper.instance.insertExpensesBatch(missing);
      return missing.length;
    } catch (_) {
      return 0;
    }
  }
}
