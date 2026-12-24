import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../layouts/responsive_layout.dart';
import '../../providers/analytics_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/scanner_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/common/custom_dropdown.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/primary_button.dart';

class ScannedProductScreen extends ConsumerStatefulWidget {
  const ScannedProductScreen({super.key});

  @override
  ConsumerState<ScannedProductScreen> createState() => _ScannedProductScreenState();
}

class _ScannedProductScreenState extends ConsumerState<ScannedProductScreen> {
  final _priceController = TextEditingController();
  int _quantity = 1;
  String _paymentMode = 'CASH';
  bool _isSaving = false;

  final List<String> _paymentModes = [
    'CASH',
    'UPI',
    'DEBIT_CARD',
    'CREDIT_CARD',
    'BANK_TRANSFER',
    'OTHER',
  ];

  @override
  void initState() {
    super.initState();
    final product = ref.read(scannerProvider).scannedProduct;
    if (product != null && product.referencePrice != null) {
      _priceController.text = product.referencePrice.toString();
    } else {
      _priceController.text = '10.00';
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _handleSaveExpense() async {
    if (_isSaving) return;
    final state = ref.read(scannerProvider);
    final product = state.scannedProduct;
    final barcode = state.scannedCode ?? product?.barcode ?? '';
    final priceStr = _priceController.text.trim();
    final price = double.tryParse(priceStr) ?? 0.0;

    if (price <= 0) return;

    setState(() => _isSaving = true);

    final success = await ref.read(scannerProvider.notifier).addBarcodeExpense(
          barcode: barcode,
          purchasePrice: price,
          quantity: _quantity,
          merchantName: product?.productName,
          paymentMode: _paymentMode,
        );

    if (!mounted) return;
    if (success) {
      ref.read(dashboardProvider.notifier).refresh();
      ref.read(analyticsProvider.notifier).fetchAllAnalytics();
      ref.read(budgetProvider.notifier).fetchBudgets();
      ref.read(transactionProvider.notifier).fetchTransactions();
    }

    if (success) {
      context.go(RouteNames.dashboard);
    } else {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(scannerProvider);
    final product = state.scannedProduct;
    final barcode = state.scannedCode ?? product?.barcode ?? '';

    final price = double.tryParse(_priceController.text.trim()) ?? 0.0;
    final totalAmount = price * _quantity;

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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.primaryPurple.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.shopping_bag_outlined, color: AppColors.primaryPurple, size: 32),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    product?.productName ?? 'Scanned Product',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Barcode: $barcode',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Purchase Price (₹)',
                          controller: _priceController,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Quantity', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.border),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove, size: 16),
                                  onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                                ),
                                Text('$_quantity', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                IconButton(
                                  icon: const Icon(Icons.add, size: 16),
                                  onPressed: () => setState(() => _quantity++),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  CustomDropdown<String>(
                    label: 'Payment Mode',
                    value: _paymentMode,
                    items: _paymentModes.map((m) {
                      return DropdownMenuItem<String>(
                        value: m,
                        child: Text(m.replaceAll('_', ' ')),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _paymentMode = val);
                    },
                  ),
                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Calculated Total Amount', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        Text(
                          CurrencyFormatter.format(totalAmount),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.expense),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  PrimaryButton(
                    text: 'Add to Expenses',
                    isLoading: _isSaving,
                    onPressed: _handleSaveExpense,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return ResponsiveLayout(
      title: 'Scanned Product Details',
      currentRoute: RouteNames.scannedProduct,
      body: content,
    );
  }
}
