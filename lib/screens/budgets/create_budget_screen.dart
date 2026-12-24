import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/validators.dart';
import '../../layouts/responsive_layout.dart';
import '../../providers/analytics_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/common/custom_dropdown.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/primary_button.dart';

class CreateBudgetScreen extends ConsumerStatefulWidget {
  const CreateBudgetScreen({super.key});

  @override
  ConsumerState<CreateBudgetScreen> createState() => _CreateBudgetScreenState();
}

class _CreateBudgetScreenState extends ConsumerState<CreateBudgetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _budgetController = TextEditingController();
  int? _selectedCategoryId;
  double _alertThreshold = 80.0;
  bool _isSaving = false;

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate() || _selectedCategoryId == null) return;
    setState(() => _isSaving = true);

    final amount = double.parse(_budgetController.text.trim());
    final success = await ref.read(budgetProvider.notifier).createBudget(
          categoryId: _selectedCategoryId!,
          budgetAmount: amount,
          alertThreshold: _alertThreshold,
        );

    if (success) {
      ref.read(dashboardProvider.notifier).refresh();
      ref.read(analyticsProvider.notifier).fetchAllAnalytics();
    }

    setState(() => _isSaving = false);
    if (success && mounted) {
      context.go(RouteNames.budgets);
    }
  }

  @override
  Widget build(BuildContext context) {
    final transactionState = ref.watch(transactionProvider);
    final expenseCategories = transactionState.categories.where((c) => c.type == 'EXPENSE').toList();

    Widget content = SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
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
                    const Text('Set Category Budget', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    CustomDropdown<int>(
                      label: 'Expense Category',
                      hint: 'Select Category',
                      value: _selectedCategoryId,
                      items: expenseCategories.map((c) {
                        return DropdownMenuItem<int>(
                          value: c.id,
                          child: Text(c.name),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedCategoryId = val),
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      label: 'Budget Limit Amount (₹)',
                      hint: 'e.g. 5000',
                      controller: _budgetController,
                      keyboardType: TextInputType.number,
                      validator: Validators.amount,
                    ),
                    const SizedBox(height: 20),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Warning Alert Threshold: ${_alertThreshold.toStringAsFixed(0)}%',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        Slider(
                          value: _alertThreshold,
                          min: 50,
                          max: 95,
                          divisions: 9,
                          label: '${_alertThreshold.toStringAsFixed(0)}%',
                          onChanged: (val) => setState(() => _alertThreshold = val),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    PrimaryButton(
                      text: 'Save Budget',
                      isLoading: _isSaving,
                      onPressed: _selectedCategoryId != null ? _handleSave : null,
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
      title: 'Set Budget',
      currentRoute: RouteNames.budgets,
      body: content,
    );
  }
}
