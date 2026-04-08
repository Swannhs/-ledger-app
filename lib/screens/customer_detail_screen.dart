import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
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
      context.read<TransactionProvider>().loadForCustomer(widget.customerId);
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
          .deleteTransaction(txId, widget.customerId);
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
          customerId: widget.customerId,
          amount: balance.abs(),
          isGiven: balance < 0,
          note: 'সমন্বয়',
        );
    if (context.mounted) {
      context.read<CustomerProvider>().loadCustomers();
      context.read<TransactionProvider>().loadForCustomer(widget.customerId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final customer =
        context.watch<CustomerProvider>().getCustomer(widget.customerId);

    if (customer == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final balance = customer.balance;
    final isPositive = balance > 0;
    final isZero = balance == 0;

    final balanceLabel = isZero
        ? 'শোধ আছে'
        : isPositive
            ? '${customer.name} আপনার কাছে বাকি আছেন'
            : 'আপনি ${customer.name}-এর কাছে বাকি আছেন';

    return Scaffold(
      appBar: AppBar(
        title: Text(customer.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.pushNamed(
              context,
              '/edit-customer',
              arguments: customer.id,
            ).then((_) => context.read<CustomerProvider>().loadCustomers()),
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
          // ── Balance Header ──────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (customer.phone != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.phone_outlined,
                            color: Colors.black45, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          customer.phone!,
                          style: GoogleFonts.notoSansBengali(
                              color: Colors.black54, fontSize: 14),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: customer.phone!),
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('নম্বর কপি হয়েছে')),
                              );
                            }
                          },
                          icon: const Icon(Icons.call_outlined, size: 16),
                          label: const Text('কপি'),
                        ),
                      ],
                    ),
                  ),
                Text(
                  formatTaka(balance),
                  style: GoogleFonts.notoSansBengali(
                    color: Colors.black87,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  balanceLabel,
                  style: GoogleFonts.notoSansBengali(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 10),
                if (!isZero)
                  OutlinedButton.icon(
                    onPressed: () => _settleUp(context, balance),
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text(Strings.settleUp),
                  ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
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
              arguments: {'customerId': customer.id, 'isGiven': true},
            ).then((_) {
              context.read<TransactionProvider>().loadForCustomer(customer.id);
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
              arguments: {'customerId': customer.id, 'isGiven': false},
            ).then((_) {
              context.read<TransactionProvider>().loadForCustomer(customer.id);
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
