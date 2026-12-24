import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/validators.dart';
import '../../layouts/responsive_layout.dart';
import '../../providers/transaction_provider.dart';
import '../../routes/route_names.dart';
import '../../services/transaction_service.dart';
import '../../widgets/common/custom_dropdown.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/primary_button.dart';

class EditTransactionScreen extends ConsumerStatefulWidget {
  final int transactionId;

  const EditTransactionScreen({super.key, required this.transactionId});

  @override
  ConsumerState<EditTransactionScreen> createState() => _EditTransactionScreenState();
}

class _EditTransactionScreenState extends ConsumerState<EditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _merchantController = TextEditingController();
  final _descController = TextEditingController();

  bool _isLoading = true;
  bool _isSubmitting = false;
  String _transactionType = 'EXPENSE';
  int? _selectedCategoryId;
  String _paymentMode = 'CASH';
  DateTime _selectedDate = DateTime.now();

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
    _loadTransaction();
  }

  Future<void> _loadTransaction() async {
    try {
      final txn = await TransactionService().getTransactionById(widget.transactionId);
      _amountController.text = txn.amount.toString();
      _merchantController.text = txn.merchantName;
      _descController.text = txn.description;
      _transactionType = txn.transactionType;
      _selectedCategoryId = txn.categoryId;
      _paymentMode = txn.paymentMode;
      _selectedDate = DateFormatter.parseApiDate(txn.transactionDate);
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _merchantController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _handleUpdate() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final data = {
      'transaction_type': _transactionType,
      'amount': double.parse(_amountController.text.trim()),
      'category_id': _selectedCategoryId,
      'merchant_name': _merchantController.text.trim(),
      'description': _descController.text.trim(),
      'transaction_date': DateFormatter.formatApiDate(_selectedDate),
      'payment_mode': _paymentMode,
    };

    final success = await ref.read(transactionProvider.notifier).updateTransaction(widget.transactionId, data);
    setState(() => _isSubmitting = false);
    if (success && mounted) {
      context.go(RouteNames.transactions);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(transactionProvider);

    if (_isLoading) {
      return const ResponsiveLayout(
        title: 'Edit Transaction',
        currentRoute: RouteNames.transactions,
        body: LoadingIndicator(message: 'Loading details...'),
      );
    }

    final filteredCategories = state.categories.where((c) => c.type == _transactionType).toList();

    Widget content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 550),
        child: Card(
          elevation: 1,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomTextField(
                    label: 'Amount (₹)',
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    validator: Validators.amount,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Merchant Name',
                    controller: _merchantController,
                    validator: (v) => Validators.required(v, 'Merchant name'),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Description',
                    controller: _descController,
                  ),
                  const SizedBox(height: 16),
                  CustomDropdown<int>(
                    label: 'Category',
                    value: _selectedCategoryId,
                    items: filteredCategories.map((c) {
                      return DropdownMenuItem<int>(
                        value: c.id,
                        child: Text(c.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() => _selectedCategoryId = val);
                    },
                  ),
                  const SizedBox(height: 16),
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
                  const SizedBox(height: 24),
                  PrimaryButton(
                    text: 'Update Transaction',
                    isLoading: _isSubmitting,
                    onPressed: _handleUpdate,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return ResponsiveLayout(
      title: 'Edit Transaction',
      currentRoute: RouteNames.transactions,
      body: content,
    );
  }
}
