import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/customer.dart';
import '../models/ledger_party_type.dart';
import '../models/ledger_transaction.dart';
import '../models/supplier.dart';

/// Singleton service that wraps all Hive I/O.
/// All boxes must be opened in main() before this service is used.
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static const _uuid = Uuid();

  Box<Customer> get _customers => Hive.box<Customer>('customers');
  Box<Supplier> get _suppliers => Hive.box<Supplier>('suppliers');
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
        .where((t) =>
            t.customerId == id && t.partyType == LedgerPartyType.customer)
        .map((t) => t.id)
        .toList();
    await _transactions.deleteAll(txKeys);
    await _customers.delete(id);
  }

  List<Supplier> getAllSuppliers() {
    return _suppliers.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Supplier? getSupplier(String id) {
    return _suppliers.values.cast<Supplier?>().firstWhere(
          (s) => s?.id == id,
          orElse: () => null,
        );
  }

  Future<Supplier> addSupplier({
    required String name,
    String? phone,
  }) async {
    final supplier = Supplier(
      id: _uuid.v4(),
      name: name,
      phone: phone?.trim().isEmpty == true ? null : phone?.trim(),
      balance: 0.0,
      createdAt: DateTime.now(),
    );
    await _suppliers.put(supplier.id, supplier);
    return supplier;
  }

  Future<void> updateSupplier(Supplier supplier) async {
    await _suppliers.put(supplier.id, supplier);
  }

  Future<void> deleteSupplier(String id) async {
    final txKeys = _transactions.values
        .where((t) =>
            t.customerId == id && t.partyType == LedgerPartyType.supplier)
        .map((t) => t.id)
        .toList();
    await _transactions.deleteAll(txKeys);
    await _suppliers.delete(id);
  }

  // ─── Transaction CRUD ─────────────────────────────────────────────────────

  List<LedgerTransaction> getTransactionsForParty(
      String partyId, LedgerPartyType partyType) {
    return _transactions.values
        .where((t) => t.customerId == partyId && t.partyType == partyType)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  List<LedgerTransaction> getAllTransactions() {
    return _transactions.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Adds a transaction and updates the customer balance atomically.
  Future<LedgerTransaction> addTransaction({
    required String partyId,
    required LedgerPartyType partyType,
    required double amount,
    required bool isGiven,
    String? note,
    DateTime? date,
  }) async {
    final tx = LedgerTransaction(
      id: _uuid.v4(),
      customerId: partyId,
      amount: amount,
      isGiven: isGiven,
      date: date ?? DateTime.now(),
      note: note?.trim().isEmpty == true ? null : note?.trim(),
      partyType: partyType,
    );
    final targetExists = partyType == LedgerPartyType.customer
        ? getCustomer(partyId) != null
        : getSupplier(partyId) != null;
    if (!targetExists) {
      throw StateError('Party not found for transaction');
    }

    await _transactions.put(tx.id, tx);

    if (partyType == LedgerPartyType.customer) {
      final customer = getCustomer(partyId);
      if (customer != null) {
        customer.balance += isGiven ? amount : -amount;
        await _customers.put(customer.id, customer);
      }
    } else {
      final supplier = getSupplier(partyId);
      if (supplier != null) {
        supplier.balance += isGiven ? amount : -amount;
        await _suppliers.put(supplier.id, supplier);
      }
    }
    return tx;
  }

  Future<void> deleteTransaction(String txId) async {
    final tx = _transactions.get(txId);
    if (tx == null) return;

    // Reverse the balance effect
    if (tx.partyType == LedgerPartyType.customer) {
      final customer = getCustomer(tx.customerId);
      if (customer != null) {
        customer.balance -= tx.isGiven ? tx.amount : -tx.amount;
        await _customers.put(customer.id, customer);
      }
    } else {
      final supplier = getSupplier(tx.customerId);
      if (supplier != null) {
        supplier.balance -= tx.isGiven ? tx.amount : -tx.amount;
        await _suppliers.put(supplier.id, supplier);
      }
    }
    await _transactions.delete(txId);
  }

  // ─── Aggregates ───────────────────────────────────────────────────────────

  /// Total amount customers owe us (বাকি পাবো)
  double get totalReceivable {
    return _customers.values
        .where((c) => c.balance > 0)
        .fold(0.0, (sum, c) => sum + c.balance) +
        _suppliers.values
            .where((s) => s.balance > 0)
            .fold(0.0, (sum, s) => sum + s.balance);
  }

  /// Total amount we owe customers (বাকি দেবো)
  double get totalPayable {
    return _customers.values
        .where((c) => c.balance < 0)
        .fold(0.0, (sum, c) => sum + c.balance.abs()) +
        _suppliers.values
            .where((s) => s.balance < 0)
            .fold(0.0, (sum, s) => sum + s.balance.abs());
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
