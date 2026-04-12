import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/customer_provider.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../widgets/customer_card.dart';
import '../widgets/empty_state.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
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
        title: const Text(Strings.customers),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Consumer<CustomerProvider>(
              builder: (context, provider, _) {
                return _ListHeaderCard(
                  totalCustomers: provider.allCustomers.length,
                  totalReceivable: provider.totalReceivable,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (q) =>
                  context.read<CustomerProvider>().setSearchQuery(q),
              decoration: const InputDecoration(
                hintText: Strings.searchCustomers,
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Consumer<CustomerProvider>(
              builder: (context, provider, _) {
                return Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChip(
                              label: Strings.filterAll,
                              selected: provider.filter == CustomerFilter.all,
                              onTap: () => context
                                  .read<CustomerProvider>()
                                  .setFilter(CustomerFilter.all),
                            ),
                            _FilterChip(
                              label: Strings.filterReceivable,
                              selected: provider.filter == CustomerFilter.receivable,
                              onTap: () => context
                                  .read<CustomerProvider>()
                                  .setFilter(CustomerFilter.receivable),
                            ),
                            _FilterChip(
                              label: Strings.filterPayable,
                              selected: provider.filter == CustomerFilter.payable,
                              onTap: () => context
                                  .read<CustomerProvider>()
                                  .setFilter(CustomerFilter.payable),
                            ),
                            _FilterChip(
                              label: Strings.filterSettled,
                              selected: provider.filter == CustomerFilter.settled,
                              onTap: () => context
                                  .read<CustomerProvider>()
                                  .setFilter(CustomerFilter.settled),
                            ),
                          ],
                        ),
                      ),
                    ),
                    PopupMenuButton<CustomerSort>(
                      icon: const Icon(Icons.sort, size: 20),
                      onSelected: (sort) =>
                          context.read<CustomerProvider>().setSort(sort),
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: CustomerSort.newest,
                          child: Text(Strings.sortNewest),
                        ),
                        PopupMenuItem(
                          value: CustomerSort.name,
                          child: Text(Strings.sortByName),
                        ),
                        PopupMenuItem(
                          value: CustomerSort.dueHighToLow,
                          child: Text(Strings.sortByDue),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          // List
          Expanded(
            child: Consumer<CustomerProvider>(
              builder: (context, provider, _) {
                final customers = provider.customers;
                if (customers.isEmpty) {
                  return EmptyState(
                    icon: Icons.people_outline,
                    title: Strings.noCustomers,
                    subtitle: Strings.addFirstCustomer,
                    action: ElevatedButton.icon(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/add-customer'),
                      icon: const Icon(Icons.add),
                      label: const Text(Strings.addCustomer),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88, top: 4),
                  itemCount: customers.length,
                  itemBuilder: (ctx, i) {
                    final c = customers[i];
                    return CustomerCard(
                      customer: c,
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/customer-detail',
                        arguments: c.id,
                      ).then((_) {
                        if (!context.mounted) return;
                        context.read<CustomerProvider>().loadCustomers();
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
        onPressed: () => Navigator.pushNamed(context, '/add-customer')
            .then((_) {
          if (!context.mounted) return;
          context.read<CustomerProvider>().loadCustomers();
        }),
        icon: const Icon(Icons.person_add),
        label: const Text(Strings.addCustomer),
      ),
    );
  }
}

class _ListHeaderCard extends StatelessWidget {
  final int totalCustomers;
  final double totalReceivable;

  const _ListHeaderCard({
    required this.totalCustomers,
    required this.totalReceivable,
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
                  'সব কাস্টমার',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$totalCustomers জন',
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
                  'মোট পাবো',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatTaka(totalReceivable),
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

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
      ),
    );
  }
}
