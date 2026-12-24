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
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/loading_indicator.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterBottomSheet(BuildContext context) {
    final state = ref.read(transactionProvider);
    final notifier = ref.read(transactionProvider.notifier);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Filter Transactions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Transaction Type', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All Types'),
                    selected: state.selectedTransactionType == null,
                    selectedColor: AppColors.primaryPurple,
                    labelStyle: TextStyle(
                      color: state.selectedTransactionType == null ? Colors.white : AppColors.primaryText,
                    ),
                    onSelected: (_) {
                      notifier.setFilter(transactionType: null);
                      Navigator.of(ctx).pop();
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Expenses Only'),
                    selected: state.selectedTransactionType == 'EXPENSE',
                    selectedColor: AppColors.primaryPurple,
                    labelStyle: TextStyle(
                      color: state.selectedTransactionType == 'EXPENSE' ? Colors.white : AppColors.primaryText,
                    ),
                    onSelected: (_) {
                      notifier.setFilter(transactionType: 'EXPENSE');
                      Navigator.of(ctx).pop();
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Income Only'),
                    selected: state.selectedTransactionType == 'INCOME',
                    selectedColor: AppColors.primaryPurple,
                    labelStyle: TextStyle(
                      color: state.selectedTransactionType == 'INCOME' ? Colors.white : AppColors.primaryText,
                    ),
                    onSelected: (_) {
                      notifier.setFilter(transactionType: 'INCOME');
                      Navigator.of(ctx).pop();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryPurple,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Apply Filters', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(transactionProvider);
    final notifier = ref.read(transactionProvider.notifier);

    Widget content = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Title + Add Transaction Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'Transactions',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryText,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => context.go(RouteNames.addTransaction),
                icon: const Icon(Icons.add, size: 18, color: Colors.white),
                label: const Text(
                  'Add Transaction',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryPurple,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Search Bar & Filter Button Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: CustomTextField(
                  label: '',
                  hint: 'Search merchant or description...',
                  controller: _searchController,
                  prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.secondaryText),
                  onChanged: (val) => notifier.setFilter(search: val),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border, width: 0.8),
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.tune_rounded, color: AppColors.primaryText, size: 20),
                  onPressed: () => _showFilterBottomSheet(context),
                  tooltip: 'Filters',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Segmented Filter Bar (All, Income, Expense)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border, width: 0.8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _SegmentedTabChip(
                    icon: Icons.list_alt_rounded,
                    label: 'All',
                    isSelected: state.selectedTransactionType == null,
                    onTap: () => notifier.setFilter(transactionType: null),
                  ),
                ),
                const SizedBox(
                  height: 24,
                  child: VerticalDivider(width: 1, color: AppColors.border),
                ),
                Expanded(
                  child: _SegmentedTabChip(
                    icon: Icons.north_east_rounded,
                    iconColor: const Color(0xFF16A34A),
                    label: 'Income',
                    isSelected: state.selectedTransactionType == 'INCOME',
                    onTap: () => notifier.setFilter(transactionType: 'INCOME'),
                  ),
                ),
                const SizedBox(
                  height: 24,
                  child: VerticalDivider(width: 1, color: AppColors.border),
                ),
                Expanded(
                  child: _SegmentedTabChip(
                    icon: Icons.south_east_rounded,
                    iconColor: const Color(0xFFDC2626),
                    label: 'Expense',
                    isSelected: state.selectedTransactionType == 'EXPENSE',
                    onTap: () => notifier.setFilter(transactionType: 'EXPENSE'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Transactions Table View
          if (state.isLoading)
            const LoadingIndicator(message: 'Loading transactions...')
          else if (state.transactions.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 36.0, horizontal: 20.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border, width: 0.8),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: AppColors.primaryPurple.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.receipt_long_rounded,
                        size: 42,
                        color: AppColors.primaryPurple,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No Transactions Found',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Try adjusting your filters or add a new transaction\nto get started.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.secondaryText,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => context.go(RouteNames.addTransaction),
                      icon: const Icon(Icons.add, size: 18, color: Colors.white),
                      label: const Text(
                        'Add Transaction',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryPurple,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 650) {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: 680,
                      child: _TransactionTableWidget(
                        transactions: state.transactions,
                        onTapRow: (txn) => context.go('${RouteNames.transactions}/${txn.id}'),
                      ),
                    ),
                  );
                }
                return _TransactionTableWidget(
                  transactions: state.transactions,
                  onTapRow: (txn) => context.go('${RouteNames.transactions}/${txn.id}'),
                );
              },
            ),

          // Pagination Controls
          if (state.pages > 1) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: state.page > 1 ? () => notifier.fetchTransactions(page: state.page - 1) : null,
                ),
                Text(
                  'Page ${state.page} of ${state.pages}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: state.page < state.pages ? () => notifier.fetchTransactions(page: state.page + 1) : null,
                ),
              ],
            ),
          ],
        ],
      ),
    );

    return ResponsiveLayout(
      title: 'Transactions',
      currentRoute: RouteNames.transactions,
      body: content,
    );
  }
}

class _TransactionTableWidget extends StatelessWidget {
  final List<TransactionModel> transactions;
  final Function(TransactionModel) onTapRow;

  const _TransactionTableWidget({
    required this.transactions,
    required this.onTapRow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Table Header Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: const [
                Expanded(
                  flex: 3,
                  child: Text(
                    'Date',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryText),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Merchant',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryText),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Category',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryText),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Payment Mode',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryText),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Type',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryText),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Amount',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryText),
                    ),
                  ),
                ),
                SizedBox(
                  width: 60,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Actions',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryText),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          // Table Rows
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: transactions.length,
            separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
            itemBuilder: (context, index) {
              final txn = transactions[index];
              final isExpense = txn.transactionType.toUpperCase() == 'EXPENSE';
              final color = isExpense ? const Color(0xFFDC2626) : const Color(0xFF16A34A);
              final badgeBg = isExpense ? const Color(0xFFFEE2E2) : const Color(0xFFDCFCE7);
              final parsedDate = DateFormatter.parseApiDate(txn.transactionDate);
              final dateStr = DateFormatter.formatShort(parsedDate);

              return InkWell(
                onTap: () => onTapRow(txn),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      // Date
                      Expanded(
                        flex: 3,
                        child: Text(
                          dateStr,
                          style: const TextStyle(fontSize: 13, color: AppColors.primaryText),
                        ),
                      ),
                      // Merchant
                      Expanded(
                        flex: 3,
                        child: Text(
                          txn.merchantName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                        ),
                      ),
                      // Category
                      Expanded(
                        flex: 3,
                        child: Text(
                          txn.categoryName ?? 'General',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, color: AppColors.primaryText),
                        ),
                      ),
                      // Payment Mode
                      Expanded(
                        flex: 3,
                        child: Text(
                          txn.paymentMode.toUpperCase(),
                          style: const TextStyle(fontSize: 13, color: AppColors.primaryText),
                        ),
                      ),
                      // Type Badge
                      Expanded(
                        flex: 2,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              txn.transactionType.toUpperCase(),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Amount
                      Expanded(
                        flex: 3,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            CurrencyFormatter.format(txn.amount),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                        ),
                      ),
                      // Actions
                      SizedBox(
                        width: 60,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: AppColors.primaryText.withOpacity(0.7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SegmentedTabChip extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SegmentedTabChip({
    required this.icon,
    this.iconColor,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryPurple : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : (iconColor ?? AppColors.primaryText),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : AppColors.primaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
