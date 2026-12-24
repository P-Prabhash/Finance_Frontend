import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/analytics_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/cards/summary_card.dart';
import '../../widgets/cards/transaction_card.dart';
import '../../widgets/charts/expense_donut_chart.dart';
import '../../widgets/charts/income_expense_chart.dart';
import '../../widgets/common/error_state.dart';
import '../../widgets/common/loading_indicator.dart';

class WebDashboard extends ConsumerWidget {
  const WebDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardProvider);
    final analyticsState = ref.watch(analyticsProvider);
    final summary = dashboardState.dashboard;

    if (dashboardState.isLoading) {
      return const LoadingIndicator(message: 'Loading financial dashboard...');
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Action bar
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Financial Overview',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryText),
            ),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () => context.go(RouteNames.addTransaction),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Transaction'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryPurple),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => context.go(RouteNames.barcodeScanner),
                  icon: const Icon(Icons.qr_code_scanner, size: 18),
                  label: const Text('Scan Barcode'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryPurple,
                    side: const BorderSide(color: AppColors.primaryPurple),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => context.go(RouteNames.uploadDocument),
                  icon: const Icon(Icons.upload_file, size: 18),
                  label: const Text('Upload Statement'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.secondaryPurple,
                    side: const BorderSide(color: AppColors.secondaryPurple),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Summary Cards Row (4 cards)
        Row(
          children: [
            Expanded(
              child: SummaryCard(
                title: 'Income',
                amount: summary.totalIncome,
                icon: Icons.arrow_upward_rounded,
                color: AppColors.income,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SummaryCard(
                title: 'Expenses',
                amount: summary.totalExpenses,
                icon: Icons.arrow_downward_rounded,
                color: AppColors.expense,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SummaryCard(
                title: 'Savings',
                amount: summary.netSavings,
                icon: Icons.account_balance_wallet_outlined,
                color: AppColors.primaryPurple,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SummaryCard(
                title: 'Budget',
                amount: summary.monthlyBudget,
                icon: Icons.pie_chart_outline_rounded,
                color: AppColors.information,
                subtitle: summary.monthlyBudget > 0
                    ? '${CurrencyFormatter.format(summary.remainingBudget)} remaining'
                    : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Middle Section: Income vs Expense Chart & Category Donut Chart
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bar Chart (60%)
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.all(20),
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
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                    ),
                    const SizedBox(height: 16),
                    IncomeExpenseChart(data: analyticsState.incomeVsExpense),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 20),
            // Donut Chart (40%)
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.all(20),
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
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                    ),
                    const SizedBox(height: 16),
                    ExpenseDonutChart(categories: summary.categoryWise),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Recent Transactions Section
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border, width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Transactions',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                  ),
                  TextButton(
                    onPressed: () => context.go(RouteNames.transactions),
                    child: const Text('View All Transactions', style: TextStyle(color: AppColors.primaryPurple)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (summary.recentTransactions.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Center(
                    child: Text(
                      'No recent transactions available.',
                      style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
                    ),
                  ),
                )
              else
                Column(
                  children: summary.recentTransactions.take(6).map((txn) {
                    return TransactionCard(
                      transaction: txn,
                      onTap: () => context.go('${RouteNames.transactions}/${txn.id}'),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
