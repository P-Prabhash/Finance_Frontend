import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/responsive_helper.dart';
import '../../layouts/responsive_layout.dart';
import '../../providers/analytics_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/charts/expense_donut_chart.dart';
import '../../widgets/charts/income_expense_chart.dart';
import '../../widgets/charts/spending_line_chart.dart';
import '../../widgets/common/loading_indicator.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(analyticsProvider);
    final notifier = ref.read(analyticsProvider.notifier);
    final isDesktop = ResponsiveHelper.isDesktop(context);

    if (state.isLoading) {
      return const ResponsiveLayout(
        title: 'Analytics',
        currentRoute: RouteNames.analytics,
        body: LoadingIndicator(message: 'Loading analytics & insights...'),
      );
    }

    // Calculate totals for summary cards
    double totalIncome = 0.0;
    double totalExpense = 0.0;
    for (final item in state.incomeVsExpense) {
      totalIncome += item.income;
      totalExpense += item.expense;
    }

    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isDesktop) ...[
          const Text(
            'Financial Analytics & Insights',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryText),
          ),
          const SizedBox(height: 14),
        ],

        // Compact Equal-Width Tabs (Monthly, Category, Trend, Savings)
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              _TabButton(
                label: 'Monthly',
                isSelected: state.selectedTab == 0,
                onTap: () => notifier.setSelectedTab(0),
              ),
              _TabButton(
                label: 'Category',
                isSelected: state.selectedTab == 1,
                onTap: () => notifier.setSelectedTab(1),
              ),
              _TabButton(
                label: 'Trend',
                isSelected: state.selectedTab == 2,
                onTap: () => notifier.setSelectedTab(2),
              ),
              _TabButton(
                label: 'Savings',
                isSelected: state.selectedTab == 3,
                onTap: () => notifier.setSelectedTab(3),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Chart Card Container
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border, width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (state.selectedTab == 0) ...[
                const Text('Monthly Income vs Expenses', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                IncomeExpenseChart(data: state.incomeVsExpense),
                const SizedBox(height: 16),
                // Summary Pills Below Chart
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.income.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.income.withOpacity(0.2)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.arrow_upward_rounded, color: AppColors.income, size: 18),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Total Income', style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
                                Text(
                                  CurrencyFormatter.format(totalIncome),
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.income),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.expense.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.expense.withOpacity(0.2)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.arrow_downward_rounded, color: AppColors.expense, size: 18),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Total Expenses', style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
                                Text(
                                  CurrencyFormatter.format(totalExpense),
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.expense),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ] else if (state.selectedTab == 1) ...[
                const Text('Expense by Category', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                ExpenseDonutChart(categories: state.categoryWise),
              ] else if (state.selectedTab == 2) ...[
                const Text('Daily Spending Trend (Last 30 Days)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                SpendingLineChart(trends: state.spendingTrends),
              ] else if (state.selectedTab == 3) ...[
                const Text('Savings Trend Comparison', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                IncomeExpenseChart(data: state.savingsTrend),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Subscriptions & Recurring Expenses
        if (state.recurringExpenses.isNotEmpty) ...[
          const Text(
            'Subscriptions & Recurring Expenses',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primaryText),
          ),
          const SizedBox(height: 10),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.recurringExpenses.length,
            itemBuilder: (ctx, idx) {
              final rec = state.recurringExpenses[idx];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.autorenew_rounded, color: AppColors.primaryPurple, size: 20),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(rec.merchantName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            Text('Frequency: ${rec.frequency}', style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                          ],
                        ),
                      ],
                    ),
                    Text(
                      CurrencyFormatter.format(rec.averageAmount),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.expense),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );

    return ResponsiveLayout(
      title: 'Analytics',
      currentRoute: RouteNames.analytics,
      body: content,
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryPurple : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : AppColors.secondaryText,
            ),
          ),
        ),
      ),
    );
  }
}
