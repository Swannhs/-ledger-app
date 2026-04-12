import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/customer.dart';
import '../models/ledger_party_type.dart';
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
              padding: const EdgeInsets.only(bottom: 88, top: 8),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: _HeroBalanceCard(
                    customerCount: custProv.allCustomers.length,
                    todayGiven: todayGiven,
                    todayReceived: todayReceived,
                    netBalance: custProv.netBalance,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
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
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Text(
                    'দ্রুত কাজ',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: _QuickActionCard(
                          onPressed: () => Navigator.pushNamed(context, '/add-customer'),
                          icon: Icons.person_add_alt_1_outlined,
                          title: 'গ্রাহক যোগ',
                          subtitle: 'নতুন হিসাব খুলুন',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickActionCard(
                          onPressed: () => Navigator.pushNamed(context, '/customers'),
                          icon: Icons.people_alt_outlined,
                          title: 'গ্রাহক তালিকা',
                          subtitle: 'বাকি দেখুন',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickActionCard(
                          onPressed: () => Navigator.pushNamed(context, '/suppliers'),
                          icon: Icons.storefront_outlined,
                          title: 'সাপ্লায়ার',
                          subtitle: 'দেনা দেখুন',
                        ),
                      ),
                    ],
                  ),
                ),

                if (topDueCustomers.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
                    child: Row(
                      children: [
                        Text(
                          'সবচেয়ে বেশি বাকি',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const Spacer(),
                        Text(
                          '${topDueCustomers.length} জন',
                          style: GoogleFonts.notoSansBengali(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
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
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryLight,
          foregroundColor: AppTheme.primaryDark,
          child: Text(customer.name[0].toUpperCase()),
        ),
        title: Text(customer.name),
        subtitle: Text(
          'বাকি ${formatTaka(customer.balance)}',
          style: GoogleFonts.notoSansBengali(
            color: AppTheme.textSecondary,
          ),
        ),
        trailing: FilledButton.tonal(
          onPressed: () => Navigator.pushNamed(
            context,
            '/add-transaction',
            arguments: {
              'partyId': customer.id,
              'partyType': LedgerPartyType.customer,
              'isGiven': false,
            },
          ),
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.primaryLight,
            foregroundColor: AppTheme.primaryDark,
            visualDensity: VisualDensity.compact,
          ),
          child: const Text('পেলাম'),
        ),
        onTap: () => Navigator.pushNamed(
          context,
          '/customer-detail',
          arguments: customer.id,
        ),
      ),
    );
  }
}

class _HeroBalanceCard extends StatelessWidget {
  final int customerCount;
  final double todayGiven;
  final double todayReceived;
  final double netBalance;

  const _HeroBalanceCard({
    required this.customerCount,
    required this.todayGiven,
    required this.todayReceived,
    required this.netBalance,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryDark, AppTheme.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'আজকের সারাংশ',
              style: GoogleFonts.notoSansBengali(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'মোট ব্যালেন্স',
            style: GoogleFonts.notoSansBengali(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            formatTaka(netBalance),
            style: GoogleFonts.notoSansBengali(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            Strings.netBalance,
            style: GoogleFonts.notoSansBengali(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          _HeroPill(
            icon: Icons.people_alt_outlined,
            label: '$customerCount জন গ্রাহক',
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _HeroMetric(
                  label: Strings.givenLabel,
                  amount: todayGiven,
                  color: AppTheme.danger,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HeroMetric(
                  label: Strings.receivedLabel,
                  amount: todayReceived,
                  color: AppTheme.given,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;

  const _HeroMetric({
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.notoSansBengali(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            formatTaka(amount),
            style: GoogleFonts.notoSansBengali(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroPill({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.notoSansBengali(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String title;
  final String subtitle;

  const _QuickActionCard({
    required this.onPressed,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: AppTheme.primaryDark, size: 20),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: GoogleFonts.notoSansBengali(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: GoogleFonts.notoSansBengali(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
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
