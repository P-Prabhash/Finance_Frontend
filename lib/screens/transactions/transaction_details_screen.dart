import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../layouts/responsive_layout.dart';
import '../../models/transaction_model.dart';
import '../../providers/transaction_provider.dart';
import '../../routes/route_names.dart';
import '../../services/transaction_service.dart';
import '../../widgets/common/confirmation_dialog.dart';
import '../../widgets/common/loading_indicator.dart';

class TransactionDetailsScreen extends ConsumerStatefulWidget {
  final int transactionId;

  const TransactionDetailsScreen({super.key, required this.transactionId});

  @override
  ConsumerState<TransactionDetailsScreen> createState() => _TransactionDetailsScreenState();
}

class _TransactionDetailsScreenState extends ConsumerState<TransactionDetailsScreen> {
  TransactionModel? _transaction;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    try {
      final txn = await TransactionService().getTransactionById(widget.transactionId);
      setState(() {
        _transaction = txn;
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => const ConfirmationDialog(
        title: 'Delete Transaction',
        message: 'Are you sure you want to delete this transaction record?',
        confirmLabel: 'Delete',
        isDanger: true,
      ),
    );

    if (confirm == true) {
      final success = await ref.read(transactionProvider.notifier).deleteTransaction(widget.transactionId);
      if (success && mounted) {
        context.go(RouteNames.transactions);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const ResponsiveLayout(
        title: 'Transaction Details',
        currentRoute: RouteNames.transactions,
        body: LoadingIndicator(message: 'Loading transaction...'),
      );
    }

    if (_transaction == null) {
      return ResponsiveLayout(
        title: 'Transaction Details',
        currentRoute: RouteNames.transactions,
        body: const Center(child: Text('Transaction record not found.')),
      );
    }

    final txn = _transaction!;
    final isExpense = txn.transactionType == 'EXPENSE';
    final amountColor = isExpense ? AppColors.expense : AppColors.income;

    Widget content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 550),
        child: Card(
          elevation: 1,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(28.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: amountColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isExpense ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                        color: amountColor,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          txn.merchantName,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                        ),
                        Text(
                          txn.transactionType,
                          style: TextStyle(fontSize: 13, color: amountColor, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  CurrencyFormatter.format(txn.amount),
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: amountColor),
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                _DetailRow(label: 'Category', value: txn.categoryName ?? 'General'),
                _DetailRow(label: 'Payment Mode', value: txn.paymentMode),
                _DetailRow(label: 'Entry Source', value: txn.entrySource),
                _DetailRow(
                  label: 'Date',
                  value: DateFormatter.formatShort(DateFormatter.parseApiDate(txn.transactionDate)),
                ),
                if (txn.description.isNotEmpty) _DetailRow(label: 'Description', value: txn.description),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.go('${RouteNames.editTransaction}/${txn.id}'),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryPurple,
                          side: const BorderSide(color: AppColors.primaryPurple),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _handleDelete,
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Delete'),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.expense),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return ResponsiveLayout(
      title: 'Transaction Details',
      currentRoute: RouteNames.transactions,
      body: content,
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.secondaryText, fontSize: 13)),
          Text(value, style: const TextStyle(color: AppColors.primaryText, fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
