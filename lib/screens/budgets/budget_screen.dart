import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/responsive_helper.dart';
import '../../layouts/responsive_layout.dart';
import '../../providers/budget_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/charts/budget_progress.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(budgetProvider);
    final isDesktop = ResponsiveHelper.isDesktop(context);

    if (state.isLoading) {
      return const ResponsiveLayout(
        title: 'Budget Management',
        currentRoute: RouteNames.budgets,
        body: LoadingIndicator(message: 'Loading budget information...'),
      );
    }

    final budget = state.currentBudget;
    final now = DateTime.now();
    final currentMonthLabel = DateFormat('MMM yyyy').format(DateTime(state.selectedYear, state.selectedMonth));

    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Heading & Action Button (Only show title on Desktop or when budget exists)
        if (isDesktop || (budget != null && budget.monthlyBudget > 0)) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (isDesktop)
                const Text(
                  'Budget Management',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                )
              else
                const Spacer(),
              ElevatedButton.icon(
                onPressed: () => context.go(RouteNames.createBudget),
                icon: const Icon(Icons.add, size: 18, color: Colors.white),
                label: const Text('Set Budget', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryPurple,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],

        if (budget == null || budget.monthlyBudget == 0)
          EmptyState(
            title: 'No monthly budget set',
            message: 'Set up a monthly spending limit to control expenses and receive warnings.',
            icon: Icons.account_balance_outlined,
            onAction: () => context.go(RouteNames.createBudget),
            actionLabel: 'Create Budget',
          )
        else ...[
          // Main Budget Summary Card (Matching Frame 4)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border, width: 0.8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primaryPurple.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.track_changes_rounded, color: AppColors.primaryPurple, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Current Month - $currentMonthLabel', style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                        Text(
                          CurrencyFormatter.format(budget.monthlyBudget),
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                        ),
                        const Text('Total Budget', style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Spent, Remaining, Utilization Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Spent', style: TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                        Text(
                          CurrencyFormatter.format(budget.spentAmount),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.expense),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text('Remaining', style: TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                        Text(
                          CurrencyFormatter.format(budget.remainingBudget),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.income),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Utilization', style: TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                        Text(
                          '${budget.utilizationPercentage.toStringAsFixed(0)}%',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryPurple),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Progress Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: (budget.utilizationPercentage / 100).clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: AppColors.border,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      budget.utilizationPercentage >= 100
                          ? AppColors.expense
                          : (budget.utilizationPercentage >= 80 ? AppColors.budgetWarning : AppColors.primaryPurple),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Category Budgets Expandable Tile / Container
          if (budget.categoryBudgets.isNotEmpty) ...[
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Row(
                        children: [
                          Icon(Icons.pie_chart_outline_rounded, color: AppColors.primaryPurple, size: 20),
                          SizedBox(width: 8),
                          Text('Category Budgets', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.secondaryText),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...budget.categoryBudgets.map(
                    (cb) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: BudgetProgressWidget(
                        categoryName: cb.categoryName,
                        spent: cb.spent,
                        limit: cb.limit,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // AI Budget Recommendations
          if (state.recommendations.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryPurple.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primaryPurple.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.lightbulb_outline, color: AppColors.primaryPurple, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Budget Recommendations',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryPurple),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...state.recommendations.map(
                    (rec) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryPurple)),
                          Expanded(child: Text(rec, style: const TextStyle(fontSize: 12, color: AppColors.primaryText))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ],
    );

    return ResponsiveLayout(
      title: 'Budget Management',
      currentRoute: RouteNames.budgets,
      body: content,
    );
  }
}
