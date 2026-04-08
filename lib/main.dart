import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'models/customer.dart';
import 'models/ledger_transaction.dart';
import 'providers/customer_provider.dart';
import 'providers/transaction_provider.dart';
import 'utils/app_theme.dart';
import 'screens/main_scaffold.dart';
import 'screens/customer_detail_screen.dart';
import 'screens/add_transaction_screen.dart';
import 'screens/add_customer_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(CustomerAdapter());
  Hive.registerAdapter(LedgerTransactionAdapter());
  await Hive.openBox<Customer>('customers');
  await Hive.openBox<LedgerTransaction>('transactions');
  runApp(const LedgerApp());
}

class LedgerApp extends StatelessWidget {
  const LedgerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CustomerProvider()),
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
      ],
      child: MaterialApp(
        title: 'হিসাবের খাতা',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        initialRoute: '/',
        routes: {
          '/': (ctx) => const MainScaffold(),
          '/add-customer': (ctx) => const AddCustomerScreen(),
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
          if (settings.name == '/add-transaction') {
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (ctx) => AddTransactionScreen(
                customerId: args['customerId'] as String,
                initialIsGiven: args['isGiven'] as bool? ?? true,
              ),
            );
          }
          return null;
        },
      ),
    );
  }
}
