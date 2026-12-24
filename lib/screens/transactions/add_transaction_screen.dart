import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/validators.dart';
import '../../layouts/responsive_layout.dart';
import '../../providers/analytics_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../routes/route_names.dart';
import '../../services/transaction_service.dart';
import '../../widgets/common/custom_dropdown.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/primary_button.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _merchantController = TextEditingController();
  final _descController = TextEditingController();

  String _transactionType = 'EXPENSE';
  int? _selectedCategoryId;
  String _paymentMode = 'CASH';
  DateTime _selectedDate = DateTime.now();
  bool _isAutoDetecting = false;
  bool _isSubmitting = false;

  final List<String> _paymentModes = [
    'CASH',
    'UPI',
    'DEBIT_CARD',
    'CREDIT_CARD',
    'BANK_TRANSFER',
    'OTHER',
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _merchantController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _autoDetectCategory() async {
    final merchant = _merchantController.text.trim();
    if (merchant.isEmpty) return;

    setState(() => _isAutoDetecting = true);
    try {
      final res = await TransactionService().classifyTransaction(merchant, _descController.text);
      if (res['category_id'] != null) {
        setState(() {
          _selectedCategoryId = res['category_id'];
        });
      }
    } catch (_) {}
    setState(() => _isAutoDetecting = false);
  }

  Future<void> _handleSave() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final success = await ref.read(transactionProvider.notifier).createTransaction(
          transactionType: _transactionType,
          amount: double.parse(_amountController.text.trim()),
          categoryId: _selectedCategoryId,
          merchantName: _merchantController.text.trim(),
          description: _descController.text.trim(),
          transactionDate: DateFormatter.formatApiDate(_selectedDate),
          paymentMode: _paymentMode,
        );

    if (success) {
      ref.read(dashboardProvider.notifier).refresh();
      ref.read(analyticsProvider.notifier).fetchAllAnalytics();
      ref.read(budgetProvider.notifier).fetchBudgets();
    }

    setState(() => _isSubmitting = false);
    if (success && mounted) {
      context.go(RouteNames.transactions);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(transactionProvider);

    final filteredCategories = state.categories.where((c) => c.type == _transactionType).toList();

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
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _transactionType = 'EXPENSE';
                                  _selectedCategoryId = null;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: _transactionType == 'EXPENSE' ? AppColors.expense : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Expense',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _transactionType == 'EXPENSE' ? Colors.white : AppColors.secondaryText,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _transactionType = 'INCOME';
                                  _selectedCategoryId = null;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: _transactionType == 'INCOME' ? AppColors.income : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Income',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _transactionType == 'INCOME' ? Colors.white : AppColors.secondaryText,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      label: 'Amount (₹)',
                      hint: '0.00',
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      validator: Validators.amount,
                      prefixIcon: const Icon(Icons.currency_rupee, size: 20, color: AppColors.primaryText),
                    ),
                    const SizedBox(height: 14),

                    CustomTextField(
                      label: 'Merchant / Source Name',
                      hint: 'e.g. Swiggy, Petrol Pump, Salary',
                      controller: _merchantController,
                      validator: (v) => Validators.required(v, 'Merchant name'),
                      onChanged: (v) {
                        if (_transactionType == 'EXPENSE') _autoDetectCategory();
                      },
                    ),
                    const SizedBox(height: 14),

                    CustomTextField(
                      label: 'Description',
                      hint: 'Optional notes',
                      controller: _descController,
                    ),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: CustomDropdown<int>(
                            label: 'Category',
                            hint: 'Select Category',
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
                        ),
                        if (_isAutoDetecting) ...[
                          const SizedBox(width: 8),
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryPurple),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),

                    CustomDropdown<String>(
                      label: 'Payment Mode',
                      value: _paymentMode,
                      items: _paymentModes.map((mode) {
                        return DropdownMenuItem<String>(
                          value: mode,
                          child: Text(mode.replaceAll('_', ' ')),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _paymentMode = val);
                      },
                    ),
                    const SizedBox(height: 14),

                    CustomTextField(
                      label: 'Transaction Date',
                      controller: TextEditingController(text: DateFormatter.formatShort(_selectedDate)),
                      readOnly: true,
                      suffixIcon: const Icon(Icons.calendar_today, size: 18, color: AppColors.secondaryText),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setState(() => _selectedDate = picked);
                        }
                      },
                    ),
                    const SizedBox(height: 20),

                    PrimaryButton(
                      text: 'Save Transaction',
                      isLoading: _isSubmitting,
                      onPressed: _handleSave,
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
      title: 'Add Transaction',
      currentRoute: RouteNames.addTransaction,
      body: content,
    );
  }
}
