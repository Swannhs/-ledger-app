import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/ledger_party_type.dart';
import '../providers/customer_provider.dart';
import '../providers/supplier_provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../widgets/summary_card.dart';

enum _Range { today, week, month, all }

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  _Range _range = _Range.month;

  DateTimeRange _getRange() {
    final now = DateTime.now();
    switch (_range) {
      case _Range.today:
        return DateTimeRange(
          start: DateTime(now.year, now.month, now.day),
          end: now,
        );
      case _Range.week:
        return DateTimeRange(
          start: now.subtract(const Duration(days: 7)),
          end: now,
        );
      case _Range.month:
        return DateTimeRange(
          start: now.subtract(const Duration(days: 30)),
          end: now,
        );
      case _Range.all:
        return DateTimeRange(
          start: DateTime(2020),
          end: now,
        );
    }
  }

  String _rangeLabel(_Range r) {
    switch (r) {
      case _Range.today:
        return Strings.today;
      case _Range.week:
        return Strings.last7Days;
      case _Range.month:
        return Strings.last30Days;
      case _Range.all:
        return Strings.allTime;
    }
  }

  @override
  Widget build(BuildContext context) {
    final range = _getRange();

    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.reports),
        automaticallyImplyLeading: false,
      ),
      body: Consumer3<CustomerProvider, SupplierProvider, TransactionProvider>(
        builder: (context, custProv, supplierProv, txProv, _) {
          final txs =
              txProv.getTransactionsBetween(range.start, range.end);
          final given = txs
              .where((t) => t.isGiven)
              .fold(0.0, (s, t) => s + t.amount);
          final received = txs
              .where((t) => !t.isGiven)
              .fold(0.0, (s, t) => s + t.amount);

          final topParties = [
            ...custProv.allCustomers
                .where((c) => c.balance > 0)
                .map((c) => (name: c.name, phone: c.phone, balance: c.balance, id: c.id, type: LedgerPartyType.customer)),
            ...supplierProv.allSuppliers
                .where((s) => s.balance > 0)
                .map((s) => (name: s.name, phone: s.phone, balance: s.balance, id: s.id, type: LedgerPartyType.supplier)),
          ]..sort((a, b) => b.balance.compareTo(a.balance));

          return ListView(
            padding: const EdgeInsets.only(bottom: 40),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryDark,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'রিপোর্ট সারাংশ',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'লেনদেন, বাকি এবং সংগ্রহ এক নজরে দেখুন',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white70,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _Range.values
                        .map((r) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(
                                  _rangeLabel(r),
                                  style: GoogleFonts.notoSansBengali(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                selected: _range == r,
                                onSelected: (_) =>
                                    setState(() => _range = r),
                              ),
                            ))
                        .toList(),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: SummaryCard(
                        label: Strings.totalGiven,
                        amount: given,
                        color: AppTheme.given,
                        icon: Icons.arrow_upward,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SummaryCard(
                        label: Strings.totalReceived,
                        amount: received,
                        color: AppTheme.received,
                        icon: Icons.arrow_downward,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: SummaryCard(
                        label: Strings.totalReceivable,
                        amount: custProv.totalReceivable,
                        color: Colors.teal.shade700,
                        icon: Icons.account_balance_wallet_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SummaryCard(
                        label: Strings.totalPayable,
                        amount: custProv.totalPayable,
                        color: Colors.deepOrange.shade700,
                        icon: Icons.money_off_outlined,
                      ),
                    ),
                  ],
                ),
              ),

              if (given > 0 || received > 0) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                  child: Text(
                    'লেনদেনের বিভাজন',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          _ReportBar(
                            label: Strings.givenLabel,
                            amount: given,
                            total: given + received,
                            color: AppTheme.given,
                          ),
                          const SizedBox(height: 16),
                          _ReportBar(
                            label: Strings.receivedLabel,
                            amount: received,
                            total: given + received,
                            color: AppTheme.received,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text(
                  'সর্বোচ্চ বাকি গ্রাহক',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              ...topParties
                  .take(5)
                  .map<Widget>(
                    (p) => ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            AppTheme.primary.withValues(alpha: 0.1),
                        child: Text(
                          p.name[0].toUpperCase(),
                          style: GoogleFonts.notoSansBengali(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                      ),
                      title: Text(p.name,
                          style: GoogleFonts.notoSansBengali(
                              fontWeight: FontWeight.w600)),
                      subtitle: Text(p.phone ?? '',
                          style:
                              GoogleFonts.notoSansBengali(fontSize: 13)),
                      trailing: Text(
                        formatTaka(p.balance),
                        style: GoogleFonts.notoSansBengali(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.given,
                        ),
                      ),
                      onTap: () => Navigator.pushNamed(
                        context,
                        p.type == LedgerPartyType.customer
                            ? '/customer-detail'
                            : '/supplier-detail',
                        arguments: p.id,
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _ReportBar extends StatelessWidget {
  final String label;
  final double amount;
  final double total;
  final Color color;

  const _ReportBar({
    required this.label,
    required this.amount,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : amount / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: GoogleFonts.notoSansBengali(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const Spacer(),
            Text(
              formatTaka(amount),
              style: GoogleFonts.notoSansBengali(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            minHeight: 10,
            value: ratio.clamp(0, 1),
            backgroundColor: AppTheme.primaryLight,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
