import 'package:flutter/material.dart';
import '../models/customer.dart';
import '../services/database_service.dart';

enum CustomerFilter { all, receivable, payable, settled }

enum CustomerSort { newest, name, dueHighToLow }

class CustomerProvider extends ChangeNotifier {
  final _db = DatabaseService.instance;

  List<Customer> _customers = [];
  String _searchQuery = '';
  CustomerFilter _filter = CustomerFilter.all;
  CustomerSort _sort = CustomerSort.newest;

  List<Customer> get allCustomers => _customers;

  CustomerFilter get filter => _filter;
  CustomerSort get sort => _sort;

  List<Customer> get customers {
    var result = _customers.toList();

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where((c) =>
              c.name.toLowerCase().contains(q) ||
              (c.phone?.contains(q) ?? false))
          .toList();
    }

    result = result.where((c) {
      switch (_filter) {
        case CustomerFilter.receivable:
          return c.balance > 0;
        case CustomerFilter.payable:
          return c.balance < 0;
        case CustomerFilter.settled:
          return c.balance == 0;
        case CustomerFilter.all:
          return true;
      }
    }).toList();

    switch (_sort) {
      case CustomerSort.name:
        result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case CustomerSort.dueHighToLow:
        result.sort((a, b) => b.balance.abs().compareTo(a.balance.abs()));
        break;
      case CustomerSort.newest:
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }

    return result;
  }

  double get totalReceivable => _db.totalReceivable;
  double get totalPayable => _db.totalPayable;
  double get netBalance => _db.netBalance;

  CustomerProvider() {
    loadCustomers();
  }

  void loadCustomers() {
    _customers = _db.getAllCustomers();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(CustomerFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  void setSort(CustomerSort sort) {
    _sort = sort;
    notifyListeners();
  }

  Future<Customer> addCustomer({
    required String name,
    String? phone,
  }) async {
    final customer = await _db.addCustomer(name: name, phone: phone);
    loadCustomers();
    return customer;
  }

  Future<void> updateCustomer({
    required String id,
    required String name,
    String? phone,
  }) async {
    final customer = _db.getCustomer(id);
    if (customer == null) return;
    customer.name = name.trim();
    customer.phone = phone?.trim().isEmpty == true ? null : phone?.trim();
    await _db.updateCustomer(customer);
    loadCustomers();
  }

  Future<void> deleteCustomer(String id) async {
    await _db.deleteCustomer(id);
    loadCustomers();
  }

  Customer? getCustomer(String id) => _db.getCustomer(id);
}
