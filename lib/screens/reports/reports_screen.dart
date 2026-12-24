import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:universal_html/html.dart' as html;
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/responsive_helper.dart';
import '../../layouts/responsive_layout.dart';
import '../../providers/report_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/primary_button.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();

  final Map<String, String> _reportTypes = {
    'monthly_summary': 'Monthly Financial Summary',
    'income_expense': 'Income and Expense Report',
    'category_wise': 'Category-Wise Expense Report',
    'budget_utilization': 'Budget Utilization Report',
    'transaction_history': 'Transaction History Report',
    'expense_prediction': 'Expense Prediction Report',
  };

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryPurple,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final formatted = DateFormat('yyyy-MM-dd').format(picked);
      if (isStart) {
        _startDateController.text = formatted;
      } else {
        _endDateController.text = formatted;
      }
      ref.read(reportProvider.notifier).setCustomDateRange(
            _startDateController.text.isNotEmpty ? _startDateController.text : null,
            _endDateController.text.isNotEmpty ? _endDateController.text : null,
          );
    }
  }

  Future<void> _handlePreviewPdf() async {
    final notifier = ref.read(reportProvider.notifier);
    final bytes = await notifier.generatePdfBytes();
    if (bytes != null && mounted) {
      context.go(RouteNames.reportPreview, extra: bytes);
    }
  }

  Future<void> _handleDownloadPdf() async {
    final notifier = ref.read(reportProvider.notifier);
    final bytes = await notifier.generatePdfBytes();
    if (bytes == null) return;

    try {
      final state = ref.read(reportProvider);
      final filename = '${state.selectedReportType}_${state.selectedYear}_${state.selectedMonth}.pdf';

      if (kIsWeb) {
        final blob = html.Blob([bytes], 'application/pdf');
        final url = html.Url.createObjectUrlFromBlob(blob);
        html.AnchorElement(href: url)
          ..setAttribute('download', filename)
          ..click();
        html.Url.revokeObjectUrl(url);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Report PDF downloaded successfully.')),
          );
        }
      } else {
        if (mounted) {
          context.go(RouteNames.reportPreview, extra: bytes);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to download report: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reportState = ref.watch(reportProvider);
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final summaryData = reportState.summaryData;

    Widget content = SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isDesktop) ...[
                const Text(
                  'Financial Reports & Statements',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                ),
                const SizedBox(height: 16),
              ],

              // Card 1: Report Configuration
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border, width: 0.8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Report Type',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: reportState.selectedReportType,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      items: _reportTypes.entries.map((entry) {
                        return DropdownMenuItem<String>(
                          value: entry.key,
                          child: Text(entry.value, style: const TextStyle(fontSize: 13)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          ref.read(reportProvider.notifier).setReportType(val);
                        }
                      },
                    ),
                    const SizedBox(height: 16),

                    // Date Filters
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('From Date', style: TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                              const SizedBox(height: 4),
                              TextField(
                                controller: _startDateController,
                                readOnly: true,
                                decoration: InputDecoration(
                                  hintText: 'YYYY-MM-DD',
                                  suffixIcon: const Icon(Icons.calendar_today, size: 16),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                onTap: () => _selectDate(context, true),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('To Date', style: TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                              const SizedBox(height: 4),
                              TextField(
                                controller: _endDateController,
                                readOnly: true,
                                decoration: InputDecoration(
                                  hintText: 'YYYY-MM-DD',
                                  suffixIcon: const Icon(Icons.calendar_today, size: 16),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                onTap: () => _selectDate(context, false),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Card 2: Live Summary Data
              if (reportState.isLoading)
                const LoadingIndicator(message: 'Retrieving live report data...')
              else if (summaryData != null) ...[
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border, width: 0.8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _reportTypes[reportState.selectedReportType] ?? 'Report Data',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                          ),
                          Text(
                            summaryData['period']?.toString() ?? '',
                            style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      if (summaryData['summary'] != null) ...[
                        _SummaryRow(
                          label: 'Total Income',
                          value: CurrencyFormatter.format(summaryData['summary']['total_income'] ?? 0),
                          color: AppColors.income,
                        ),
                        _SummaryRow(
                          label: 'Total Expenses',
                          value: CurrencyFormatter.format(summaryData['summary']['total_expenses'] ?? 0),
                          color: AppColors.expense,
                        ),
                        _SummaryRow(
                          label: 'Net Savings',
                          value: CurrencyFormatter.format(summaryData['summary']['net_savings'] ?? 0),
                          color: AppColors.primaryPurple,
                        ),
                        _SummaryRow(
                          label: 'Monthly Budget Target',
                          value: CurrencyFormatter.format(summaryData['summary']['monthly_budget'] ?? 0),
                          color: AppColors.information,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Card 3: PDF Generation & Preview Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: reportState.isGeneratingPdf ? null : _handlePreviewPdf,
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                      label: const Text('Preview PDF'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        foregroundColor: AppColors.primaryPurple,
                        side: const BorderSide(color: AppColors.primaryPurple),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton(
                      text: 'Download PDF',
                      icon: Icons.download_rounded,
                      isLoading: reportState.isGeneratingPdf,
                      onPressed: _handleDownloadPdf,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );

    return ResponsiveLayout(
      title: 'Reports',
      currentRoute: RouteNames.reports,
      body: content,
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.secondaryText)),
          Text(
            value,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}
