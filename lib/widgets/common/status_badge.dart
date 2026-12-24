import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String text;
  final Color color;

  const StatusBadge({
    super.key,
    required this.text,
    required this.color,
  });

  factory StatusBadge.budget(double utilization) {
    if (utilization >= 100) {
      return const StatusBadge(text: 'Exceeded', color: AppColors.expense);
    } else if (utilization >= 80) {
      return const StatusBadge(text: 'Warning', color: AppColors.budgetWarning);
    } else {
      return const StatusBadge(text: 'On Track', color: AppColors.income);
    }
  }

  factory StatusBadge.document(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
        return const StatusBadge(text: 'Completed', color: AppColors.income);
      case 'PROCESSING':
        return const StatusBadge(text: 'Processing', color: AppColors.information);
      case 'FAILED':
        return const StatusBadge(text: 'Failed', color: AppColors.expense);
      default:
        return const StatusBadge(text: 'Queued', color: AppColors.secondaryText);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3), width: 0.8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
