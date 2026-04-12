import 'package:flutter/material.dart';

import '../models/sync_status.dart';
import '../services/auth_service.dart';
import '../services/sync_service.dart';

class AppStateProvider extends ChangeNotifier {
  final _auth = AuthService.instance;
  final _sync = SyncService.instance;
  Locale _locale = const Locale('bn');

  Locale get locale => _locale;
  bool get isSignedIn => _auth.isSignedIn;
  String? get userLabel => _auth.userLabel;
  SyncStatus get syncStatus => _sync.status;
  DateTime? get lastSyncedAt => _sync.lastSyncedAt;

  void setLocale(Locale locale) {
    _locale = locale;
    notifyListeners();
  }

  Future<void> signInDemo() async {
    await _auth.signInDemo();
    notifyListeners();
  }

  Future<void> signOut() async {
    await _auth.signOut();
    notifyListeners();
  }

  Future<void> syncNow() async {
    notifyListeners();
    await _sync.syncNow();
    notifyListeners();
  }
}
