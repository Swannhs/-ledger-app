import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/ledger_party_type.dart';
import '../providers/supplier_provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/transaction_tile.dart';

class SupplierDetailScreen extends StatefulWidget {
  final String supplierId;

  const SupplierDetailScreen({super.key, required this.supplierId});

  @override
  State<SupplierDetailScreen> createState() => _SupplierDetailScreenState();
}

class _SupplierDetailScreenState extends State<SupplierDetailScreen> {
  bool? _txTypeFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context
          .read<TransactionProvider>()
          .loadForParty(widget.supplierId, LedgerPartyType.supplier);
    });
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(Strings.deleteSupplier, style: GoogleFonts.notoSansBengali()),
        content: Text(
          Strings.deleteSupplierConfirm,
          style: GoogleFonts.notoSansBengali(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(Strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              Strings.delete,
              style: TextStyle(color: AppTheme.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<SupplierProvider>().deleteSupplier(widget.supplierId);
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _confirmDeleteTx(String txId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(Strings.deleteTransaction, style: GoogleFonts.notoSansBengali()),
        content: Text(
          Strings.deleteTransactionConfirm,
          style: GoogleFonts.notoSansBengali(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(Strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              Strings.delete,
              style: TextStyle(color: AppTheme.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<TransactionProvider>().deleteTransaction(
            txId,
            widget.supplierId,
            LedgerPartyType.supplier,
          );
      if (mounted) context.read<SupplierProvider>().loadSuppliers();
    }
  }

  @override
  Widget build(BuildContext context) {
    final supplier = context.watch<SupplierProvider>().getSupplier(widget.supplierId);

    if (supplier == null) {
      return const Scaffold(
        body: EmptyState(
          icon: Icons.storefront_outlined,
          title: 'সাপ্লায়ার পাওয়া যায়নি',
          subtitle: 'এই হিসাবটি হয়তো মুছে ফেলা হয়েছে',
        ),
      );
    }

    final balance = supplier.balance;
    final isPositive = balance > 0;
    final isZero = balance == 0;
    final balanceLabel = isZero
        ? 'শোধ আছে'
        : isPositive
            ? '${supplier.name} আপনার কাছে বাকি আছেন'
            : 'আপনি ${supplier.name}-এর কাছে বাকি আছেন';
    final balanceTone = isZero
        ? Colors.white
        : isPositive
            ? const Color(0xFFFFF3DC)
            : const Color(0xFFFFE1D9);

    return Scaffold(
      appBar: AppBar(
        title: Text(supplier.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => Navigator.pushNamed(
              context,
              '/share-summary',
              arguments: {
                'partyName': supplier.name,
                'balance': supplier.balance,
                'partyType': LedgerPartyType.supplier,
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.pushNamed(
              context,
              '/edit-supplier',
              arguments: supplier.id,
            ).then((_) {
              if (!context.mounted) return;
              context.read<SupplierProvider>().loadSuppliers();
            }),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _confirmDelete,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: _SupplierBalanceHeaderCard(
              supplierName: supplier.name,
              phone: supplier.phone,
              balance: balance,
              balanceLabel: balanceLabel,
              balanceTone: balanceTone,
              isZero: isZero,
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
                    onDelete: () => _confirmDeleteTx(txs[i].id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: 'supplier-given',
            onPressed: () => Navigator.pushNamed(
              context,
              '/add-transaction',
              arguments: {
                'partyId': supplier.id,
                'partyType': LedgerPartyType.supplier,
                'isGiven': true,
              },
            ).then((_) {
              if (!context.mounted) return;
              context
                  .read<TransactionProvider>()
                  .loadForParty(supplier.id, LedgerPartyType.supplier);
              context.read<SupplierProvider>().loadSuppliers();
            }),
            backgroundColor: AppTheme.given,
            icon: const Icon(Icons.arrow_upward),
            label: const Text(Strings.givenLabel),
          ),
          const SizedBox(height: 10),
          FloatingActionButton.extended(
            heroTag: 'supplier-received',
            onPressed: () => Navigator.pushNamed(
              context,
              '/add-transaction',
              arguments: {
                'partyId': supplier.id,
                'partyType': LedgerPartyType.supplier,
                'isGiven': false,
              },
            ).then((_) {
              if (!context.mounted) return;
              context
                  .read<TransactionProvider>()
                  .loadForParty(supplier.id, LedgerPartyType.supplier);
              context.read<SupplierProvider>().loadSuppliers();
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

class _SupplierBalanceHeaderCard extends StatelessWidget {
  final String supplierName;
  final String? phone;
  final double balance;
  final String balanceLabel;
  final Color balanceTone;
  final bool isZero;

  const _SupplierBalanceHeaderCard({
    required this.supplierName,
    required this.phone,
    required this.balance,
    required this.balanceLabel,
    required this.balanceTone,
    required this.isZero,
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
            supplierName,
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
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: phone!));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('নম্বর কপি হয়েছে')),
                      );
                    }
                  },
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
        ],
      ),
    );
  }
}
