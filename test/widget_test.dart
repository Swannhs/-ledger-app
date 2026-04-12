// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:ledger_app/main.dart';
import 'package:ledger_app/models/customer.dart';
import 'package:ledger_app/models/ledger_party_type.dart';
import 'package:ledger_app/models/ledger_transaction.dart';
import 'package:ledger_app/models/supplier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('ledger_test_');
    Hive.init(dir.path);
    Hive.registerAdapter(CustomerAdapter());
    Hive.registerAdapter(SupplierAdapter());
    Hive.registerAdapter(LedgerPartyTypeAdapter());
    Hive.registerAdapter(LedgerTransactionAdapter());
    await Hive.openBox<Customer>('customers');
    await Hive.openBox<Supplier>('suppliers');
    await Hive.openBox<LedgerTransaction>('transactions');
  });

  tearDownAll(() async {
    await Hive.close();
  });

  testWidgets('Ledger app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const LedgerApp());
    await tester.pumpAndSettle();

    expect(find.byType(LedgerApp), findsOneWidget);
  });
}
