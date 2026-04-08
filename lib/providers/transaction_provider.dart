import 'package:flutter/material.dart';
import '../models/ledger_transaction.dart';
import '../services/database_service.dart';

class TransactionProvider extends ChangeNotifier {
  final _db = DatabaseService.instance;

  List<LedgerTransaction> _transactions = [];
  String? _currentCustomerId;

  List<LedgerTransaction> get transactions => _transactions;

  double get totalGiven => _db.totalGiven;
  double get totalReceived => _db.totalReceived;

  void loadForCustomer(String customerId) {
    _currentCustomerId = customerId;
    _transactions = _db.getTransactionsForCustomer(customerId);
    notifyListeners();
  }

  Future<void> addTransaction({
    required String customerId,
    required double amount,
    required bool isGiven,
    String? note,
    DateTime? date,
  }) async {
    await _db.addTransaction(
      customerId: customerId,
      amount: amount,
      isGiven: isGiven,
      note: note,
      date: date,
    );
    if (_currentCustomerId == customerId) {
      loadForCustomer(customerId);
    }
  }

  Future<void> deleteTransaction(String txId, String customerId) async {
    await _db.deleteTransaction(txId);
    if (_currentCustomerId == customerId) {
      loadForCustomer(customerId);
    }
  }

  List<LedgerTransaction> getTransactionsBetween(
          DateTime from, DateTime to) =>
      _db.getTransactionsBetween(from, to);
}
