import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/analytics_model.dart';

class IncomeExpenseChart extends StatelessWidget {
  final List<MonthlyIncomeExpense> data;

  const IncomeExpenseChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(
        child: Text(
          'No chart data available',
          style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
        ),
      );
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Row(
              children: [
                Container(width: 12, height: 12, color: AppColors.income),
                const SizedBox(width: 4),
                const Text('Income', style: TextStyle(fontSize: 12, color: AppColors.secondaryText)),
              ],
            ),
            const SizedBox(width: 16),
            Row(
              children: [
                Container(width: 12, height: 12, color: AppColors.expense),
                const SizedBox(width: 4),
                const Text('Expense', style: TextStyle(fontSize: 12, color: AppColors.secondaryText)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              barGroups: List.generate(data.length, (i) {
                final item = data[i];
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: item.income,
                      color: AppColors.income,
                      width: 12,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    BarChartRodData(
                      toY: item.expense,
                      color: AppColors.expense,
                      width: 12,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ],
                );
              }),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (val, meta) {
                      final idx = val.toInt();
                      if (idx >= 0 && idx < data.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            data[idx].monthLabel,
                            style: const TextStyle(fontSize: 10, color: AppColors.secondaryText),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
            ),
          ),
        ),
      ],
    );
  }
}
