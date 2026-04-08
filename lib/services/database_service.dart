import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/customer.dart';
import '../models/ledger_transaction.dart';

/// Singleton service that wraps all Hive I/O.
/// All boxes must be opened in main() before this service is used.
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static const _uuid = Uuid();

  Box<Customer> get _customers => Hive.box<Customer>('customers');
  Box<LedgerTransaction> get _transactions =>
      Hive.box<LedgerTransaction>('transactions');

  // ─── Customer CRUD ────────────────────────────────────────────────────────

  List<Customer> getAllCustomers() {
    return _customers.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Customer? getCustomer(String id) {
    return _customers.values.cast<Customer?>().firstWhere(
          (c) => c?.id == id,
          orElse: () => null,
        );
  }

  Future<Customer> addCustomer({
    required String name,
    String? phone,
  }) async {
    final customer = Customer(
      id: _uuid.v4(),
      name: name,
      phone: phone?.trim().isEmpty == true ? null : phone?.trim(),
      balance: 0.0,
      createdAt: DateTime.now(),
    );
    await _customers.put(customer.id, customer);
    return customer;
  }

  Future<void> updateCustomer(Customer customer) async {
    await _customers.put(customer.id, customer);
  }

  Future<void> deleteCustomer(String id) async {
    // Delete all transactions for this customer first
    final txKeys = _transactions.values
        .where((t) => t.customerId == id)
        .map((t) => t.id)
        .toList();
    await _transactions.deleteAll(txKeys);
    await _customers.delete(id);
  }

  // ─── Transaction CRUD ─────────────────────────────────────────────────────

  List<LedgerTransaction> getTransactionsForCustomer(String customerId) {
    return _transactions.values
        .where((t) => t.customerId == customerId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  List<LedgerTransaction> getAllTransactions() {
    return _transactions.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Adds a transaction and updates the customer balance atomically.
  Future<LedgerTransaction> addTransaction({
    required String customerId,
    required double amount,
    required bool isGiven,
    String? note,
    DateTime? date,
  }) async {
    final tx = LedgerTransaction(
      id: _uuid.v4(),
      customerId: customerId,
      amount: amount,
      isGiven: isGiven,
      date: date ?? DateTime.now(),
      note: note?.trim().isEmpty == true ? null : note?.trim(),
    );
    await _transactions.put(tx.id, tx);

    // Update cached balance on the customer record
    final customer = getCustomer(customerId);
    if (customer != null) {
      // isGiven = we gave → balance goes up (customer owes us more)
      // !isGiven = we received → balance goes down
      customer.balance += isGiven ? amount : -amount;
      await _customers.put(customer.id, customer);
    }
    return tx;
  }

  Future<void> deleteTransaction(String txId) async {
    final tx = _transactions.get(txId);
    if (tx == null) return;

    // Reverse the balance effect
    final customer = getCustomer(tx.customerId);
    if (customer != null) {
      customer.balance -= tx.isGiven ? tx.amount : -tx.amount;
      await _customers.put(customer.id, customer);
    }
    await _transactions.delete(txId);
  }

  // ─── Aggregates ───────────────────────────────────────────────────────────

  /// Total amount customers owe us (বাকি পাবো)
  double get totalReceivable {
    return _customers.values
        .where((c) => c.balance > 0)
        .fold(0.0, (sum, c) => sum + c.balance);
  }

  /// Total amount we owe customers (বাকি দেবো)
  double get totalPayable {
    return _customers.values
        .where((c) => c.balance < 0)
        .fold(0.0, (sum, c) => sum + c.balance.abs());
  }

  /// Net receivable (positive means we are owed overall)
  double get netBalance => totalReceivable - totalPayable;

  /// Total money given (দিলাম)
  double get totalGiven {
    return _transactions.values
        .where((t) => t.isGiven)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// Total money received (পেলাম)
  double get totalReceived {
    return _transactions.values
        .where((t) => !t.isGiven)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// Transactions in a given date range
  List<LedgerTransaction> getTransactionsBetween(
      DateTime from, DateTime to) {
    return _transactions.values
        .where((t) =>
            t.date.isAfter(from.subtract(const Duration(seconds: 1))) &&
            t.date.isBefore(to.add(const Duration(days: 1))))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }
}
