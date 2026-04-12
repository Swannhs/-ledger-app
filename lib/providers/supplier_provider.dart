import 'package:flutter/material.dart';

import '../models/supplier.dart';
import '../services/database_service.dart';

class SupplierProvider extends ChangeNotifier {
  final _db = DatabaseService.instance;

  List<Supplier> _suppliers = [];
  String _searchQuery = '';

  List<Supplier> get allSuppliers => _suppliers;

  List<Supplier> get suppliers {
    if (_searchQuery.isEmpty) {
      return _suppliers;
    }
    final q = _searchQuery.toLowerCase();
    return _suppliers
        .where((s) =>
            s.name.toLowerCase().contains(q) ||
            (s.phone?.contains(q) ?? false))
        .toList();
  }

  SupplierProvider() {
    loadSuppliers();
  }

  void loadSuppliers() {
    _suppliers = _db.getAllSuppliers();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Supplier? getSupplier(String id) => _db.getSupplier(id);

  Future<void> addSupplier({
    required String name,
    String? phone,
  }) async {
    await _db.addSupplier(name: name, phone: phone);
    loadSuppliers();
  }

  Future<void> updateSupplier({
    required String id,
    required String name,
    String? phone,
  }) async {
    final supplier = _db.getSupplier(id);
    if (supplier == null) return;
    supplier.name = name.trim();
    supplier.phone = phone?.trim().isEmpty == true ? null : phone?.trim();
    await _db.updateSupplier(supplier);
    loadSuppliers();
  }

  Future<void> deleteSupplier(String id) async {
    await _db.deleteSupplier(id);
    loadSuppliers();
  }
}
