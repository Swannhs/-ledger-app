import '../models/sync_status.dart';

class SyncService {
  SyncService._();
  static final SyncService instance = SyncService._();

  SyncStatus _status = SyncStatus.localOnly;
  DateTime? _lastSyncedAt;

  SyncStatus get status => _status;
  DateTime? get lastSyncedAt => _lastSyncedAt;

  Future<void> syncNow() async {
    _status = SyncStatus.syncing;
    await Future<void>.delayed(const Duration(milliseconds: 600));
    _status = SyncStatus.localOnly;
  }
}
