import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'models/customer.dart';
import 'models/ledger_party_type.dart';
import 'models/ledger_transaction.dart';
import 'models/supplier.dart';
import 'providers/app_state_provider.dart';
import 'providers/customer_provider.dart';
import 'providers/supplier_provider.dart';
import 'providers/transaction_provider.dart';
import 'utils/app_theme.dart';
import 'utils/constants.dart';
import 'screens/main_scaffold.dart';
import 'screens/customer_detail_screen.dart';
import 'screens/add_transaction_screen.dart';
import 'screens/add_customer_screen.dart';
import 'screens/customer_list_screen.dart';
import 'screens/add_supplier_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/supplier_detail_screen.dart';
import 'screens/supplier_list_screen.dart';
import 'screens/share_summary_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(CustomerAdapter());
  Hive.registerAdapter(SupplierAdapter());
  Hive.registerAdapter(LedgerPartyTypeAdapter());
  Hive.registerAdapter(LedgerTransactionAdapter());
  await Hive.openBox<Customer>('customers');
  await Hive.openBox<Supplier>('suppliers');
  await Hive.openBox<LedgerTransaction>('transactions');
  runApp(const LedgerApp());
}

class LedgerApp extends StatelessWidget {
  const LedgerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppStateProvider()),
        ChangeNotifierProvider(create: (_) => CustomerProvider()),
        ChangeNotifierProvider(create: (_) => SupplierProvider()),
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
      ],
      child: Consumer<AppStateProvider>(
        builder: (context, appState, _) => MaterialApp(
          title: Strings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.theme,
          locale: appState.locale,
          initialRoute: '/',
          routes: {
            '/': (ctx) => const MainScaffold(),
            '/add-customer': (ctx) => const AddCustomerScreen(),
            '/customers': (ctx) => const CustomerListScreen(),
            '/suppliers': (ctx) => const SupplierListScreen(),
            '/add-supplier': (ctx) => const AddSupplierScreen(),
            '/settings': (ctx) => const SettingsScreen(),
          },
          onGenerateRoute: (settings) {
            if (settings.name == '/edit-customer') {
              final customerId = settings.arguments as String;
              return MaterialPageRoute(
                builder: (ctx) => AddCustomerScreen(customerId: customerId),
              );
            }
            if (settings.name == '/customer-detail') {
              final customerId = settings.arguments as String;
              return MaterialPageRoute(
                builder: (ctx) => CustomerDetailScreen(customerId: customerId),
              );
            }
            if (settings.name == '/supplier-detail') {
              final supplierId = settings.arguments as String;
              return MaterialPageRoute(
                builder: (ctx) => SupplierDetailScreen(supplierId: supplierId),
              );
            }
            if (settings.name == '/edit-supplier') {
              final supplierId = settings.arguments as String;
              return MaterialPageRoute(
                builder: (ctx) => AddSupplierScreen(supplierId: supplierId),
              );
            }
            if (settings.name == '/share-summary') {
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute(
                builder: (ctx) => ShareSummaryScreen(
                  partyName: args['partyName'] as String,
                  balance: args['balance'] as double,
                  partyType: args['partyType'] as LedgerPartyType,
                ),
              );
            }
            if (settings.name == '/add-transaction') {
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute(
                builder: (ctx) => AddTransactionScreen(
                  partyId: args['partyId'] as String,
                  partyType:
                      args['partyType'] as LedgerPartyType? ?? LedgerPartyType.customer,
                  initialIsGiven: args['isGiven'] as bool? ?? true,
                ),
              );
            }
            return null;
          },
        ),
      ),
    );
  }
}
