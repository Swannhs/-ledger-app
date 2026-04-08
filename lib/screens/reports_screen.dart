import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/customer_provider.dart';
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
      body: Consumer2<CustomerProvider, TransactionProvider>(
        builder: (context, custProv, txProv, _) {
          final txs =
              txProv.getTransactionsBetween(range.start, range.end);
          final given = txs
              .where((t) => t.isGiven)
              .fold(0.0, (s, t) => s + t.amount);
          final received = txs
              .where((t) => !t.isGiven)
              .fold(0.0, (s, t) => s + t.amount);

          return ListView(
            padding: const EdgeInsets.only(bottom: 40),
            children: [
              // ── Date Range Selector ────────────────────────────────────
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
                                selectedColor: AppTheme.primary,
                                labelStyle: TextStyle(
                                  color: _range == r
                                      ? Colors.white
                                      : Colors.black54,
                                ),
                                onSelected: (_) =>
                                    setState(() => _range = r),
                              ),
                            ))
                        .toList(),
                  ),
                ),
              ),

              // ── Summary Cards ──────────────────────────────────────────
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

              // ── Overall Balance Cards ──────────────────────────────────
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

              // ── Pie Chart ─────────────────────────────────────────────
              if (given > 0 || received > 0) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                  child: Text(
                    'লেনদেনের বিভাজন',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                SizedBox(
                  height: 200,
                  child: PieChart(
                    PieChartData(
                      sections: [
                        PieChartSectionData(
                          value: given,
                          color: AppTheme.given,
                          title: formatTaka(given),
                          titleStyle: GoogleFonts.notoSansBengali(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          radius: 80,
                        ),
                        PieChartSectionData(
                          value: received,
                          color: AppTheme.received,
                          title: formatTaka(received),
                          titleStyle: GoogleFonts.notoSansBengali(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          radius: 80,
                        ),
                      ],
                      centerSpaceRadius: 0,
                      sectionsSpace: 2,
                    ),
                  ),
                ),
                // Legend
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Legend(
                          color: AppTheme.given,
                          label: Strings.givenLabel),
                      const SizedBox(width: 24),
                      _Legend(
                          color: AppTheme.received,
                          label: Strings.receivedLabel),
                    ],
                  ),
                ),
              ],

              // ── Top Customers by Balance ───────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text(
                  'সর্বোচ্চ বাকি গ্রাহক',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              ...(custProv.customers
                      .where((c) => c.balance > 0)
                      .toList()
                    ..sort((a, b) => b.balance.compareTo(a.balance)))
                  .take(5)
                  .map<Widget>(
                    (c) => ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            AppTheme.primary.withValues(alpha: 0.1),
                        child: Text(
                          c.name[0].toUpperCase(),
                          style: GoogleFonts.notoSansBengali(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                      ),
                      title: Text(c.name,
                          style: GoogleFonts.notoSansBengali(
                              fontWeight: FontWeight.w600)),
                      subtitle: Text(c.phone ?? '',
                          style:
                              GoogleFonts.notoSansBengali(fontSize: 13)),
                      trailing: Text(
                        formatTaka(c.balance),
                        style: GoogleFonts.notoSansBengali(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.given,
                        ),
                      ),
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/customer-detail',
                        arguments: c.id,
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

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: GoogleFonts.notoSansBengali(
                fontSize: 13, color: Colors.black54)),
      ],
    );
  }
}
