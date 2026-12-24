import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';

class BudgetProgressWidget extends StatelessWidget {
  final String categoryName;
  final double spent;
  final double limit;

  const BudgetProgressWidget({
    super.key,
    required this.categoryName,
    required this.spent,
    required this.limit,
  });

  @override
  Widget build(BuildContext context) {
    final double percentage = limit > 0 ? (spent / limit) * 100 : 0.0;
    final color = percentage >= 100
        ? AppColors.expense
        : (percentage >= 80 ? AppColors.budgetWarning : AppColors.income);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              categoryName,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primaryText),
            ),
            Text(
              '${CurrencyFormatter.format(spent)} / ${CurrencyFormatter.format(limit)}',
              style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (percentage / 100).clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: AppColors.border,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
