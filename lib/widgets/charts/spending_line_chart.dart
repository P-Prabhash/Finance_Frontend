import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/analytics_model.dart';

class SpendingLineChart extends StatelessWidget {
  final List<DailySpendingTrend> trends;

  const SpendingLineChart({super.key, required this.trends});

  @override
  Widget build(BuildContext context) {
    if (trends.isEmpty) {
      return const Center(
        child: Text(
          'No spending trend data available',
          style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
        ),
      );
    }

    final spots = List.generate(trends.length, (i) => FlSpot(i.toDouble(), trends[i].amount));

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppColors.primaryPurple,
              barWidth: 3,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.primaryPurple.withOpacity(0.12),
              ),
            ),
          ],
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: (trends.length / 5).clamp(1.0, 10.0),
                getTitlesWidget: (val, meta) {
                  final idx = val.toInt();
                  if (idx >= 0 && idx < trends.length) {
                    final dateStr = trends[idx].date;
                    final parts = dateStr.split('-');
                    final label = parts.length >= 3 ? '${parts[2]}/${parts[1]}' : dateStr;
                    return Text(
                      label,
                      style: const TextStyle(fontSize: 9, color: AppColors.secondaryText),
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
    );
  }
}
