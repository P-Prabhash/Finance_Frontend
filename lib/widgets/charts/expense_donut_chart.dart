import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/dashboard_model.dart';

class ExpenseDonutChart extends StatelessWidget {
  final List<CategorySpending> categories;

  const ExpenseDonutChart({super.key, required this.categories});

  static const List<Color> palette = [
    Color(0xFF2563EB),
    Color(0xFF7C3AED),
    Color(0xFF16A34A),
    Color(0xFFF59E0B),
    Color(0xFFDC2626),
    Color(0xFF0891B2),
    Color(0xFF64748B),
  ];

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const Center(
        child: Text(
          'No category breakdown data',
          style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
        ),
      );
    }

    final double totalAmount = categories.fold(0, (sum, item) => sum + item.amount);

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: Stack(
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 55,
                  sections: List.generate(categories.length, (i) {
                    final cat = categories[i];
                    final color = palette[i % palette.length];
                    return PieChartSectionData(
                      color: color,
                      value: cat.amount,
                      title: '${cat.percentage.toStringAsFixed(0)}%',
                      radius: 30,
                      titleStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    );
                  }),
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Total Spent',
                      style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      CurrencyFormatter.formatCompact(totalAmount),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: List.generate(categories.length, (i) {
            final cat = categories[i];
            final color = palette[i % palette.length];
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 4),
                Text(
                  '${cat.categoryName} (${cat.percentage.toStringAsFixed(0)}%)',
                  style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }
}
