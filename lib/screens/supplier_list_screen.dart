import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/supplier_provider.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../widgets/customer_card.dart';
import '../widgets/empty_state.dart';

class SupplierListScreen extends StatefulWidget {
  const SupplierListScreen({super.key});

  @override
  State<SupplierListScreen> createState() => _SupplierListScreenState();
}

class _SupplierListScreenState extends State<SupplierListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.suppliers),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Consumer<SupplierProvider>(
              builder: (context, provider, _) {
                final totalPayable = provider.allSuppliers
                    .where((s) => s.balance < 0)
                    .fold<double>(0, (sum, s) => sum + s.balance.abs());
                return _SupplierHeaderCard(
                  totalSuppliers: provider.allSuppliers.length,
                  totalPayable: totalPayable,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (q) =>
                  context.read<SupplierProvider>().setSearchQuery(q),
              decoration: const InputDecoration(
                hintText: Strings.searchSuppliers,
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: Consumer<SupplierProvider>(
              builder: (context, provider, _) {
                final suppliers = provider.suppliers;
                if (suppliers.isEmpty) {
                  return EmptyState(
                    icon: Icons.storefront_outlined,
                    title: Strings.noSuppliers,
                    subtitle: Strings.addFirstSupplier,
                    action: ElevatedButton.icon(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/add-supplier'),
                      icon: const Icon(Icons.add),
                      label: const Text(Strings.addSupplier),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88, top: 4),
                  itemCount: suppliers.length,
                  itemBuilder: (ctx, i) {
                    final supplier = suppliers[i];
                    return CustomerCard(
                      customer: supplier,
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/supplier-detail',
                        arguments: supplier.id,
                      ).then((_) {
                        if (!context.mounted) return;
                        context.read<SupplierProvider>().loadSuppliers();
                      }),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/add-supplier').then((_) {
          if (!context.mounted) return;
          context.read<SupplierProvider>().loadSuppliers();
        }),
        icon: const Icon(Icons.person_add),
        label: const Text(Strings.addSupplier),
      ),
    );
  }
}

class _SupplierHeaderCard extends StatelessWidget {
  final int totalSuppliers;
  final double totalPayable;

  const _SupplierHeaderCard({
    required this.totalSuppliers,
    required this.totalPayable,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: AppTheme.primaryDark,
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'সব সাপ্লায়ার',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$totalSuppliers জন',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'মোট দেবো',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatTaka(totalPayable),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
