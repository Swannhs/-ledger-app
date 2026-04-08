import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/customer.dart';
import '../providers/customer_provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/empty_state.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(Strings.appName),
      ),
      body: Consumer2<CustomerProvider, TransactionProvider>(
        builder: (context, custProv, txProv, _) {
          final allTx = txProv.getTransactionsBetween(
            DateTime.now().subtract(const Duration(days: 30)),
            DateTime.now(),
          );
          final recent = allTx.take(8).toList();

          final today = DateTime.now();
          final todayTx = allTx.where((t) => _isSameDay(t.date, today)).toList();
          final todayGiven =
              todayTx.where((t) => t.isGiven).fold(0.0, (sum, t) => sum + t.amount);
          final todayReceived =
              todayTx.where((t) => !t.isGiven).fold(0.0, (sum, t) => sum + t.amount);

          final topDueCustomers = custProv.allCustomers
              .where((c) => c.balance > 0)
              .toList()
            ..sort((a, b) => b.balance.compareTo(a.balance));

          return RefreshIndicator(
            onRefresh: () async {
              custProv.loadCustomers();
            },
            child: ListView(
              padding: const EdgeInsets.only(bottom: 80, top: 8),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: SummaryCard(
                          label: Strings.totalReceivable,
                          amount: custProv.totalReceivable,
                          color: AppTheme.given,
                          icon: Icons.south_east,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SummaryCard(
                          label: Strings.totalPayable,
                          amount: custProv.totalPayable,
                          color: AppTheme.danger,
                          icon: Icons.north_east,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'আজকের হিসাব',
                            style: GoogleFonts.notoSansBengali(
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${Strings.givenLabel}: ${formatTaka(todayGiven)}   •   ${Strings.receivedLabel}: ${formatTaka(todayReceived)}',
                            style: GoogleFonts.notoSansBengali(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${Strings.netBalance}: ${formatTaka(custProv.netBalance)}',
                            style: GoogleFonts.notoSansBengali(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.pushNamed(context, '/add-customer'),
                          icon: const Icon(Icons.person_add_alt_1_outlined),
                          label: const Text('গ্রাহক যোগ'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.pushNamed(context, '/customers'),
                          icon: const Icon(Icons.people_alt_outlined),
                          label: const Text('গ্রাহক তালিকা'),
                        ),
                      ),
                    ],
                  ),
                ),

                if (topDueCustomers.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
                    child: Text(
                      'সবচেয়ে বেশি বাকি',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  ...topDueCustomers.take(3).map(
                        (c) => _DueCustomerTile(customer: c),
                      ),
                ],

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
                  child: Text(
                    Strings.recentTransactions,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),

                if (recent.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: Strings.noTransactionsYet,
                      subtitle: 'গ্রাহক যোগ করে লেনদেন শুরু করুন',
                    ),
                  )
                else
                  ...recent.map((tx) => TransactionTile(transaction: tx)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DueCustomerTile extends StatelessWidget {
  final Customer customer;

  const _DueCustomerTile({required this.customer});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppTheme.primaryLight,
        foregroundColor: Colors.black87,
        child: Text(customer.name[0].toUpperCase()),
      ),
      title: Text(customer.name),
      subtitle: Text(formatTaka(customer.balance)),
      trailing: OutlinedButton(
        onPressed: () => Navigator.pushNamed(
          context,
          '/add-transaction',
          arguments: {'customerId': customer.id, 'isGiven': false},
        ),
        child: const Text('পেলাম'),
      ),
      onTap: () => Navigator.pushNamed(
        context,
        '/customer-detail',
        arguments: customer.id,
      ),
    );
  }
}

// ─── Stub for direct route navigation (kept for named route compatibility) ───
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // The real home is inside MainScaffold — redirect there
    return const HomeTab();
  }
}
