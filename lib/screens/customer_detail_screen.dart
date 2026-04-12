import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/ledger_party_type.dart';
import '../providers/customer_provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/empty_state.dart';

class CustomerDetailScreen extends StatefulWidget {
  final String customerId;

  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  bool? _txTypeFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context
          .read<TransactionProvider>()
          .loadForParty(widget.customerId, LedgerPartyType.customer);
    });
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(Strings.deleteCustomer,
            style: GoogleFonts.notoSansBengali()),
        content: Text(Strings.deleteCustomerConfirm,
            style: GoogleFonts.notoSansBengali()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(Strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(Strings.delete,
                style:
                    const TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<CustomerProvider>().deleteCustomer(widget.customerId);
      if (context.mounted) Navigator.pop(context);
    }
  }

  Future<void> _confirmDeleteTx(
      BuildContext context, String txId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(Strings.deleteTransaction,
            style: GoogleFonts.notoSansBengali()),
        content: Text(Strings.deleteTransactionConfirm,
            style: GoogleFonts.notoSansBengali()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(Strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(Strings.delete,
                style: const TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context
          .read<TransactionProvider>()
          .deleteTransaction(
            txId,
            widget.customerId,
            LedgerPartyType.customer,
          );
      if (context.mounted) {
        context.read<CustomerProvider>().loadCustomers();
      }
    }
  }

  Future<void> _settleUp(BuildContext context, double balance) async {
    if (balance == 0) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(Strings.settleUp),
        content: const Text(Strings.settleUpConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(Strings.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(Strings.confirm),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await context.read<TransactionProvider>().addTransaction(
          partyId: widget.customerId,
          partyType: LedgerPartyType.customer,
          amount: balance.abs(),
          isGiven: balance < 0,
          note: 'সমন্বয়',
        );
    if (context.mounted) {
      context.read<CustomerProvider>().loadCustomers();
      context
          .read<TransactionProvider>()
          .loadForParty(widget.customerId, LedgerPartyType.customer);
    }
  }

  @override
  Widget build(BuildContext context) {
    final customer =
        context.watch<CustomerProvider>().getCustomer(widget.customerId);

    if (customer == null) {
      return const Scaffold(
        body: EmptyState(
          icon: Icons.person_off_outlined,
          title: 'গ্রাহক পাওয়া যায়নি',
          subtitle: 'এই হিসাবটি হয়তো মুছে ফেলা হয়েছে',
        ),
      );
    }

    final balance = customer.balance;
    final isPositive = balance > 0;
    final isZero = balance == 0;

    final balanceLabel = isZero
        ? 'শোধ আছে'
        : isPositive
            ? '${customer.name} আপনার কাছে বাকি আছেন'
            : 'আপনি ${customer.name}-এর কাছে বাকি আছেন';
    final balanceTone = isZero
        ? Colors.white
        : isPositive
            ? const Color(0xFFFFF3DC)
            : const Color(0xFFFFE1D9);

    return Scaffold(
      appBar: AppBar(
        title: Text(customer.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => Navigator.pushNamed(
              context,
              '/share-summary',
              arguments: {
                'partyName': customer.name,
                'balance': customer.balance,
                'partyType': LedgerPartyType.customer,
              },
            ),
            tooltip: Strings.shareReminder,
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.pushNamed(
              context,
              '/edit-customer',
              arguments: customer.id,
            ).then((_) {
              if (!context.mounted) return;
              context.read<CustomerProvider>().loadCustomers();
            }),
            tooltip: Strings.editCustomer,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context),
            tooltip: Strings.deleteCustomer,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: _BalanceHeaderCard(
              customerName: customer.name,
              phone: customer.phone,
              balance: balance,
              balanceLabel: balanceLabel,
              balanceTone: balanceTone,
              isZero: isZero,
              onCopyPhone: customer.phone == null
                  ? null
                  : () async {
                      await Clipboard.setData(
                        ClipboardData(text: customer.phone!),
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('নম্বর কপি হয়েছে')),
                        );
                      }
                    },
              onSettleUp: !isZero ? () => _settleUp(context, balance) : null,
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text(Strings.allTransactions),
                    selected: _txTypeFilter == null,
                    onSelected: (_) => setState(() => _txTypeFilter = null),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text(Strings.onlyGiven),
                    selected: _txTypeFilter == true,
                    onSelected: (_) => setState(() => _txTypeFilter = true),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text(Strings.onlyReceived),
                    selected: _txTypeFilter == false,
                    onSelected: (_) => setState(() => _txTypeFilter = false),
                  ),
                ],
              ),
            ),
          ),

          // ── Transactions List ─────────────────────────────────────────
          Expanded(
            child: Consumer<TransactionProvider>(
              builder: (context, txProv, _) {
                final txs = txProv.transactions
                    .where((t) =>
                        _txTypeFilter == null || t.isGiven == _txTypeFilter)
                    .toList();
                if (txs.isEmpty) {
                  return const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: Strings.noTransactions,
                    subtitle: 'নিচের বাটন চেপে লেনদেন যোগ করুন',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(top: 12, bottom: 100),
                  itemCount: txs.length,
                  itemBuilder: (ctx, i) => TransactionTile(
                    transaction: txs[i],
                    onDelete: () =>
                        _confirmDeleteTx(context, txs[i].id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      // ── FAB: Add Transaction ────────────────────────────────────────────
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: 'given',
            onPressed: () => Navigator.pushNamed(
              context,
              '/add-transaction',
              arguments: {
                'partyId': customer.id,
                'partyType': LedgerPartyType.customer,
                'isGiven': true,
              },
            ).then((_) {
              if (!context.mounted) return;
              context
                  .read<TransactionProvider>()
                  .loadForParty(customer.id, LedgerPartyType.customer);
              context.read<CustomerProvider>().loadCustomers();
            }),
            backgroundColor: AppTheme.given,
            icon: const Icon(Icons.arrow_upward),
            label: const Text(Strings.givenLabel),
          ),
          const SizedBox(height: 10),
          FloatingActionButton.extended(
            heroTag: 'received',
            onPressed: () => Navigator.pushNamed(
              context,
              '/add-transaction',
              arguments: {
                'partyId': customer.id,
                'partyType': LedgerPartyType.customer,
                'isGiven': false,
              },
            ).then((_) {
              if (!context.mounted) return;
              context
                  .read<TransactionProvider>()
                  .loadForParty(customer.id, LedgerPartyType.customer);
              context.read<CustomerProvider>().loadCustomers();
            }),
            backgroundColor: AppTheme.received,
            icon: const Icon(Icons.arrow_downward),
            label: const Text(Strings.receivedLabel),
          ),
        ],
      ),
    );
  }
}

class _BalanceHeaderCard extends StatelessWidget {
  final String customerName;
  final String? phone;
  final double balance;
  final String balanceLabel;
  final Color balanceTone;
  final bool isZero;
  final Future<void> Function()? onCopyPhone;
  final VoidCallback? onSettleUp;

  const _BalanceHeaderCard({
    required this.customerName,
    required this.phone,
    required this.balance,
    required this.balanceLabel,
    required this.balanceTone,
    required this.isZero,
    required this.onCopyPhone,
    required this.onSettleUp,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryDark, AppTheme.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            customerName,
            style: GoogleFonts.notoSansBengali(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          if (phone != null)
            Row(
              children: [
                const Icon(Icons.phone_outlined, color: Colors.white70, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    phone!,
                    style: GoogleFonts.notoSansBengali(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: onCopyPhone,
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  icon: const Icon(Icons.copy_outlined, size: 16),
                  label: const Text('কপি'),
                ),
              ],
            ),
          if (phone != null) const SizedBox(height: 10),
          Text(
            formatTaka(balance),
            style: GoogleFonts.notoSansBengali(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            balanceLabel,
            style: GoogleFonts.notoSansBengali(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: balanceTone.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isZero ? 'শোধ হয়েছে' : 'বর্তমান বাকি',
                  style: GoogleFonts.notoSansBengali(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              if (!isZero)
                OutlinedButton.icon(
                  onPressed: onSettleUp,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white24),
                  ),
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: const Text(Strings.settleUp),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
