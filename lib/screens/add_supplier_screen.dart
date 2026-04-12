import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/supplier_provider.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';

class AddSupplierScreen extends StatefulWidget {
  final String? supplierId;

  const AddSupplierScreen({super.key, this.supplierId});

  @override
  State<AddSupplierScreen> createState() => _AddSupplierScreenState();
}

class _AddSupplierScreenState extends State<AddSupplierScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isSaving = false;

  bool get _isEditMode => widget.supplierId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      final supplier =
          context.read<SupplierProvider>().getSupplier(widget.supplierId!);
      if (supplier != null) {
        _nameController.text = supplier.name;
        _phoneController.text = supplier.phone ?? '';
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    if (_isEditMode) {
      await context.read<SupplierProvider>().updateSupplier(
            id: widget.supplierId!,
            name: _nameController.text.trim(),
            phone: _phoneController.text.trim().isEmpty
                ? null
                : _phoneController.text.trim(),
          );
    } else {
      await context.read<SupplierProvider>().addSupplier(
            name: _nameController.text.trim(),
            phone: _phoneController.text.trim().isEmpty
                ? null
                : _phoneController.text.trim(),
          );
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? Strings.editSupplier : Strings.addSupplier),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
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
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        _isEditMode ? Icons.edit_outlined : Icons.storefront_outlined,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _isEditMode ? 'সাপ্লায়ারের তথ্য আপডেট করুন' : 'নতুন সাপ্লায়ার যোগ করুন',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'সাপ্লায়ারের নাম ও নম্বর সংরক্ষণ করুন',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      style: GoogleFonts.notoSansBengali(fontSize: 16),
                      decoration: const InputDecoration(
                        labelText: Strings.supplierName,
                        prefixIcon: Icon(Icons.storefront_outlined),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return Strings.enterValidName;
                        }
                        if (v.trim().length < 2) return Strings.enterValidName;
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      style: GoogleFonts.notoSansBengali(fontSize: 16),
                      decoration: const InputDecoration(
                        labelText: Strings.phoneNumber,
                        prefixIcon: Icon(Icons.phone_outlined),
                        hintText: '01XXXXXXXXX',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(_isEditMode ? 'আপডেট করুন' : Strings.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
