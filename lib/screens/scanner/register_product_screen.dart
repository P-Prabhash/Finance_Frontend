import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/validators.dart';
import '../../layouts/responsive_layout.dart';
import '../../providers/scanner_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/common/custom_dropdown.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/primary_button.dart';

class RegisterProductScreen extends ConsumerStatefulWidget {
  const RegisterProductScreen({super.key});

  @override
  ConsumerState<RegisterProductScreen> createState() => _RegisterProductScreenState();
}

class _RegisterProductScreenState extends ConsumerState<RegisterProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _barcodeController = TextEditingController();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _priceController = TextEditingController();
  int? _selectedCategoryId;
  bool _isRegistering = false;

  @override
  void initState() {
    super.initState();
    final scannedCode = ref.read(scannerProvider).scannedCode;
    if (scannedCode != null) {
      _barcodeController.text = scannedCode;
    }
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _nameController.dispose();
    _brandController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_isRegistering || !_formKey.currentState!.validate()) return;
    setState(() => _isRegistering = true);

    final refPrice = double.tryParse(_priceController.text.trim());

    final success = await ref.read(scannerProvider.notifier).registerProduct(
          barcode: _barcodeController.text.trim(),
          productName: _nameController.text.trim(),
          brand: _brandController.text.trim().isNotEmpty ? _brandController.text.trim() : null,
          categoryId: _selectedCategoryId,
          referencePrice: refPrice,
        );

    if (!mounted) return;
    if (success) {
      context.go(RouteNames.scannedProduct);
    } else {
      setState(() => _isRegistering = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final transactionState = ref.watch(transactionProvider);
    final expenseCategories = transactionState.categories.where((c) => c.type == 'EXPENSE').toList();

    Widget content = SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 550),
          child: Card(
            elevation: 1,
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Register Unknown Product',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'This barcode is not registered. Add it to your catalogue.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Barcode',
                      controller: _barcodeController,
                      validator: (v) => Validators.required(v, 'Barcode'),
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      label: 'Product Name',
                      hint: 'e.g. Parle-G Biscuits',
                      controller: _nameController,
                      validator: (v) => Validators.required(v, 'Product name'),
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      label: 'Brand',
                      hint: 'e.g. Parle',
                      controller: _brandController,
                    ),
                    const SizedBox(height: 14),
                    CustomDropdown<int>(
                      label: 'Expense Category',
                      value: _selectedCategoryId,
                      items: expenseCategories.map((c) {
                        return DropdownMenuItem<int>(
                          value: c.id,
                          child: Text(c.name),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedCategoryId = val),
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      label: 'Reference Price (₹)',
                      hint: 'Optional reference price',
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      text: 'Register Product',
                      isLoading: _isRegistering,
                      onPressed: _handleRegister,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return ResponsiveLayout(
      title: 'Register Product',
      currentRoute: RouteNames.registerProduct,
      body: content,
    );
  }
}
