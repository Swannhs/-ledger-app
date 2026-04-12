import 'package:flutter/material.dart';
import '../models/ledger_party_type.dart';
import '../models/ledger_transaction.dart';
import '../services/database_service.dart';

class TransactionProvider extends ChangeNotifier {
  final _db = DatabaseService.instance;

  List<LedgerTransaction> _transactions = [];
  String? _currentPartyId;
  LedgerPartyType _currentPartyType = LedgerPartyType.customer;

  List<LedgerTransaction> get transactions => _transactions;

  double get totalGiven => _db.totalGiven;
  double get totalReceived => _db.totalReceived;

  void loadForParty(String partyId, LedgerPartyType partyType) {
    _currentPartyId = partyId;
    _currentPartyType = partyType;
    _transactions = _db.getTransactionsForParty(partyId, partyType);
    notifyListeners();
  }

  Future<void> addTransaction({
    required String partyId,
    required LedgerPartyType partyType,
    required double amount,
    required bool isGiven,
    String? note,
    DateTime? date,
  }) async {
    await _db.addTransaction(
      partyId: partyId,
      partyType: partyType,
      amount: amount,
      isGiven: isGiven,
      note: note,
      date: date,
    );
    if (_currentPartyId == partyId && _currentPartyType == partyType) {
      loadForParty(partyId, partyType);
    }
  }

  Future<void> deleteTransaction(
      String txId, String partyId, LedgerPartyType partyType) async {
    await _db.deleteTransaction(txId);
    if (_currentPartyId == partyId && _currentPartyType == partyType) {
      loadForParty(partyId, partyType);
    }
  }

  List<LedgerTransaction> getTransactionsBetween(
          DateTime from, DateTime to) =>
      _db.getTransactionsBetween(from, to);
}
