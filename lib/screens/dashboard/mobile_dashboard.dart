import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/analytics_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/cards/summary_card.dart';
import '../../widgets/cards/transaction_card.dart';
import '../../widgets/charts/budget_progress.dart';
import '../../widgets/charts/expense_donut_chart.dart';
import '../../widgets/charts/income_expense_chart.dart';
import '../../widgets/common/error_state.dart';
import '../../widgets/common/loading_indicator.dart';

class MobileDashboard extends ConsumerWidget {
  const MobileDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final dashboardState = ref.watch(dashboardProvider);
    final analyticsState = ref.watch(analyticsProvider);
    final user = authState.user;
    final summary = dashboardState.dashboard;

    if (dashboardState.isLoading) {
      return const LoadingIndicator(message: 'Loading financial overview...');
    }

    if (dashboardState.errorMessage != null && dashboardState.errorMessage!.isNotEmpty) {
      return ErrorState(
        message: dashboardState.errorMessage!,
        onRetry: () {
          ref.read(dashboardProvider.notifier).refresh();
          ref.read(analyticsProvider.notifier).fetchAllAnalytics();
        },
      );
    }

    final now = DateTime.now();
    final selectedMonth = dashboardState.selectedMonth ?? summary.month ?? now.month;
    final selectedYear = dashboardState.selectedYear ?? summary.year ?? now.year;
    final dateLabel = DateFormat('MMM yyyy').format(DateTime(selectedYear, selectedMonth));

    return RefreshIndicator(
      onRefresh: () async {
        ref.read(dashboardProvider.notifier).refresh();
        ref.read(analyticsProvider.notifier).fetchAllAnalytics();
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section 1: Welcome Header & Month Picker
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hi, ${user?.fullName ?? "User"} 👋',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Here\'s your financial summary',
                        style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<int>(
                  onSelected: (month) {
                    ref.read(dashboardProvider.notifier).fetchDashboard(month: month, year: selectedYear);
                  },
                  itemBuilder: (ctx) => List.generate(12, (i) {
                    final m = i + 1;
                    final label = DateFormat('MMMM').format(DateTime(selectedYear, m));
                    return PopupMenuItem<int>(
                      value: m,
                      child: Text(label, style: const TextStyle(fontSize: 13)),
                    );
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Text(dateLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_drop_down, size: 18),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Section 2: Financial Summary (2x2 Grid Cards)
            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    title: 'Total Income',
                    amount: summary.totalIncome,
                    icon: Icons.arrow_upward_rounded,
                    color: AppColors.income,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SummaryCard(
                    title: 'Total Expenses',
                    amount: summary.totalExpenses,
                    icon: Icons.arrow_downward_rounded,
                    color: AppColors.expense,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    title: 'Total Savings',
                    amount: summary.netSavings,
                    icon: Icons.account_balance_wallet_outlined,
                    color: AppColors.primaryPurple,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SummaryCard(
                    title: 'Monthly Budget',
                    amount: summary.monthlyBudget,
                    icon: Icons.pie_chart_outline_rounded,
                    color: AppColors.information,
                    subtitle: summary.monthlyBudget > 0
                        ? '${CurrencyFormatter.format(summary.remainingBudget)} left'
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Section 3: Quick Actions (Add Income, Add Expense, Scan Barcode, Upload Document)
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryText),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _QuickActionButton(
                    icon: Icons.add_circle_outline,
                    label: 'Add Transact',
                    color: AppColors.primaryPurple,
                    onTap: () => context.go(RouteNames.addTransaction),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _QuickActionButton(
                    icon: Icons.qr_code_scanner,
                    label: 'Scan Barcode',
                    color: AppColors.secondaryPurple,
                    onTap: () => context.go(RouteNames.barcodeScanner),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _QuickActionButton(
                    icon: Icons.document_scanner_outlined,
                    label: 'Scan Receipt',
                    color: AppColors.information,
                    onTap: () => context.go(RouteNames.receiptCamera),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _QuickActionButton(
                    icon: Icons.upload_file_outlined,
                    label: 'Upload PDF',
                    color: AppColors.income,
                    onTap: () => context.go(RouteNames.uploadDocument),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Section 4: Expense by Category Donut Chart
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 0.8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Expense by Category',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                  ),
                  const SizedBox(height: 12),
                  ExpenseDonutChart(categories: summary.categoryWise),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Section 5: Monthly Income vs Expenses Bar Chart
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 0.8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Monthly Income vs Expenses',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                  ),
                  const SizedBox(height: 12),
                  IncomeExpenseChart(data: analyticsState.incomeVsExpense),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Section 6: Budget Overview Progress
            if (summary.monthlyBudget > 0) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border, width: 0.8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Budget Overview',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                    ),
                    const SizedBox(height: 10),
                    BudgetProgressWidget(
                      categoryName: 'Overall Monthly Budget',
                      spent: summary.totalExpenses,
                      limit: summary.monthlyBudget,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Section 7: Recent Transactions List
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Transactions',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                ),
                TextButton(
                  onPressed: () => context.go(RouteNames.transactions),
                  child: const Text('View All', style: TextStyle(color: AppColors.primaryPurple, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (summary.recentTransactions.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20.0),
                child: Center(
                  child: Text(
                    'No recent transactions found.',
                    style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
                  ),
                ),
              )
            else
              ...summary.recentTransactions.take(5).map(
                    (txn) => TransactionCard(
                      transaction: txn,
                      onTap: () => context.go('${RouteNames.transactions}/${txn.id}'),
                    ),
                  ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
