import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/customer_provider.dart';
import '../utils/constants.dart';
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
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: customers.length,
                  itemBuilder: (ctx, i) {
                    final c = customers[i];
                    return CustomerCard(
                      customer: c,
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/customer-detail',
                        arguments: c.id,
                      ).then((_) =>
                          context.read<CustomerProvider>().loadCustomers()),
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
            .then((_) => context.read<CustomerProvider>().loadCustomers()),
        icon: const Icon(Icons.person_add),
        label: const Text(Strings.addCustomer),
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
      ),
    );
  }
}
