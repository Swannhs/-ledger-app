import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/ledger_party_type.dart';
import '../providers/transaction_provider.dart';
import '../providers/customer_provider.dart';
import '../providers/supplier_provider.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';

class AddTransactionScreen extends StatefulWidget {
  final String partyId;
  final LedgerPartyType partyType;
  final bool initialIsGiven;

  const AddTransactionScreen({
    super.key,
    required this.partyId,
    required this.partyType,
    this.initialIsGiven = true,
  });

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late bool _isGiven;
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _isGiven = widget.initialIsGiven;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme:
              const ColorScheme.light(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final amount = double.parse(_amountController.text.replaceAll(',', ''));

    await context.read<TransactionProvider>().addTransaction(
          partyId: widget.partyId,
          partyType: widget.partyType,
          amount: amount,
          isGiven: _isGiven,
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
          date: _selectedDate,
        );

    if (!mounted) return;
    if (widget.partyType == LedgerPartyType.customer) {
      context.read<CustomerProvider>().loadCustomers();
    } else {
      context.read<SupplierProvider>().loadSuppliers();
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final partyName = widget.partyType == LedgerPartyType.customer
        ? context.read<CustomerProvider>().getCustomer(widget.partyId)?.name ?? ''
        : context.read<SupplierProvider>().getSupplier(widget.partyId)?.name ?? '';
    final partyLabel = widget.partyType == LedgerPartyType.customer
        ? Strings.customerName
        : Strings.supplierName;

    return Scaffold(
      appBar: AppBar(
        title: Text(Strings.addTransaction),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryLight,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.person, color: AppTheme.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                partyName,
                                style: GoogleFonts.notoSansBengali(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                partyLabel,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'পরিমাণ',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _amountController.text.trim().isEmpty
                          ? '৳ 0'
                          : formatTaka(
                              double.tryParse(
                                    _amountController.text.replaceAll(',', ''),
                                  ) ??
                                  0,
                            ),
                      style: GoogleFonts.notoSansBengali(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Text(
                'লেনদেনের ধরন',
                style: GoogleFonts.notoSansBengali(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _TypeButton(
                      label: Strings.givenLabel,
                      sublabel: 'আপনি দিয়েছেন',
                      icon: Icons.arrow_upward,
                      color: AppTheme.given,
                      selected: _isGiven,
                      onTap: () => setState(() => _isGiven = true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TypeButton(
                      label: Strings.receivedLabel,
                      sublabel: 'আপনি পেয়েছেন',
                      icon: Icons.arrow_downward,
                      color: AppTheme.received,
                      selected: !_isGiven,
                      onTap: () => setState(() => _isGiven = false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Text(
                Strings.amount,
                style: GoogleFonts.notoSansBengali(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountController,
                onChanged: (_) => setState(() {}),
                keyboardType: const TextInputType.numberWithOptions(
                    decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                      RegExp(r'^\d+\.?\d{0,2}')),
                ],
                style: GoogleFonts.notoSansBengali(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                decoration: InputDecoration(
                  hintText: '০',
                  hintStyle: GoogleFonts.notoSansBengali(
                    fontSize: 24,
                    color: AppTheme.textSecondary,
                  ),
                  prefixText: '৳  ',
                  prefixStyle: GoogleFonts.notoSansBengali(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textSecondary,
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return Strings.enterValidAmount;
                  }
                  final parsed = double.tryParse(v.replaceAll(',', ''));
                  if (parsed == null || parsed <= 0) {
                    return Strings.enterValidAmount;
                  }
                  return null;
                },
                autofocus: true,
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _noteController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: Strings.note,
                  prefixIcon: Icon(Icons.notes),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 20),

              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today,
                          color: AppTheme.primary),
                      const SizedBox(width: 12),
                      Text(
                        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        style: GoogleFonts.notoSansBengali(
                          fontSize: 15,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.edit, color: AppTheme.textSecondary, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // ── Save Button ─────────────────────────────────────────
              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _isGiven ? AppTheme.given : AppTheme.received,
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(
                        '${_isGiven ? Strings.givenLabel : Strings.receivedLabel} — ${Strings.save}',
                        style: GoogleFonts.notoSansBengali(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final String sublabel;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.sublabel,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? color : AppTheme.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? color : AppTheme.border,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : const [
                  BoxShadow(
                    color: AppTheme.shadow,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          children: [
            Icon(icon,
                color: selected ? Colors.white : color, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: GoogleFonts.notoSansBengali(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: selected ? Colors.white : color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sublabel,
              style: GoogleFonts.notoSansBengali(
                fontSize: 11,
                color: selected ? Colors.white70 : Colors.black38,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
