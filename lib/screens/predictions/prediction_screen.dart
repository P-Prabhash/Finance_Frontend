import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../layouts/responsive_layout.dart';
import '../../providers/prediction_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/charts/prediction_chart.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/primary_button.dart';

class PredictionScreen extends ConsumerWidget {
  const PredictionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(predictionProvider);

    if (state.isLoading) {
      return const ResponsiveLayout(
        title: 'Expense Prediction',
        currentRoute: RouteNames.predictions,
        body: LoadingIndicator(message: 'Generating ML expense forecast...'),
      );
    }

    final forecast = state.forecast;

    if (forecast == null || !forecast.hasSufficientData) {
      return ResponsiveLayout(
        title: 'Expense Prediction',
        currentRoute: RouteNames.predictions,
        body: EmptyState(
          title: 'Insufficient transaction history',
          message: 'At least 2-3 months of recorded expense data is required for ML forecasting.',
          icon: Icons.auto_graph_outlined,
          onAction: () => ref.read(predictionProvider.notifier).generateNewPrediction(),
          actionLabel: 'Check Forecast Again',
        ),
      );
    }

    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Expense Forecast',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryText),
            ),
            ElevatedButton.icon(
              onPressed: () => ref.read(predictionProvider.notifier).generateNewPrediction(),
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Recalculate Forecast'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryPurple),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Highlight Card for Next Month
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Next Month (${forecast.targetMonth}) Forecast',
                style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.85), fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 6),
              Text(
                CurrencyFormatter.format(forecast.predictedTotalExpense),
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                'Generated based on historical machine learning regression models.',
                style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.7)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Historical & Predicted Line Chart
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
              const Text('Historical vs Predicted Expenses', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              PredictionChart(history: forecast.history),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Category Wise Forecast
        if (forecast.categoryForecasts.isNotEmpty) ...[
          const Text('Category-Wise Forecast', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: forecast.categoryForecasts.length,
            itemBuilder: (ctx, idx) {
              final cat = forecast.categoryForecasts[idx];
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
                    Text(cat.categoryName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(
                      CurrencyFormatter.format(cat.predictedAmount),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.secondaryPurple),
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
      title: 'Expense Prediction',
      currentRoute: RouteNames.predictions,
      body: content,
    );
  }
}
