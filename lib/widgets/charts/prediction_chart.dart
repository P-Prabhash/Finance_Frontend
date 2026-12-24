import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/prediction_model.dart';

class PredictionChart extends StatelessWidget {
  final List<HistoryPoint> history;

  const PredictionChart({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return const Center(
        child: Text(
          'Insufficient data for expense prediction chart',
          style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
        ),
      );
    }

    final actualSpots = <FlSpot>[];
    final predictedSpots = <FlSpot>[];

    for (int i = 0; i < history.length; i++) {
      actualSpots.add(FlSpot(i.toDouble(), history[i].actualAmount));
      if (history[i].predictedAmount != null) {
        predictedSpots.add(FlSpot(i.toDouble(), history[i].predictedAmount!));
      }
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Row(
              children: [
                Container(width: 12, height: 12, color: AppColors.primaryPurple),
                const SizedBox(width: 4),
                const Text('Actual', style: TextStyle(fontSize: 12, color: AppColors.secondaryText)),
              ],
            ),
            const SizedBox(width: 16),
            Row(
              children: [
                Container(width: 12, height: 12, color: AppColors.secondaryPurple),
                const SizedBox(width: 4),
                const Text('Predicted', style: TextStyle(fontSize: 12, color: AppColors.secondaryText)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              lineBarsData: [
                LineChartBarData(
                  spots: actualSpots,
                  isCurved: true,
                  color: AppColors.primaryPurple,
                  barWidth: 3,
                  dotData: const FlDotData(show: true),
                ),
                if (predictedSpots.isNotEmpty)
                  LineChartBarData(
                    spots: predictedSpots,
                    isCurved: true,
                    color: AppColors.secondaryPurple,
                    barWidth: 2,
                    dashArray: [5, 5],
                    dotData: const FlDotData(show: true),
                  ),
              ],
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (val, meta) {
                      final idx = val.toInt();
                      if (idx >= 0 && idx < history.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            history[idx].monthLabel,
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
