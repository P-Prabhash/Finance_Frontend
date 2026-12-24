import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../layouts/responsive_layout.dart';
import '../../providers/document_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/primary_button.dart';

class ExtractedTransactionsScreen extends ConsumerStatefulWidget {
  final int documentId;

  const ExtractedTransactionsScreen({super.key, required this.documentId});

  @override
  ConsumerState<ExtractedTransactionsScreen> createState() => _ExtractedTransactionsScreenState();
}

class _ExtractedTransactionsScreenState extends ConsumerState<ExtractedTransactionsScreen> {
  bool _isConfirming = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(documentProvider.notifier).fetchExtractedData(widget.documentId);
    });
  }

  Future<void> _handleConfirm() async {
    setState(() => _isConfirming = true);
    final success = await ref.read(documentProvider.notifier).confirmTransactions();
    setState(() => _isConfirming = false);

    if (success && mounted) {
      context.go(RouteNames.transactions);
    }
  }

  @override
  Widget build(BuildContext context) {
    final docState = ref.watch(documentProvider);
    final notifier = ref.read(documentProvider.notifier);

    if (docState.isLoading) {
      return const ResponsiveLayout(
        title: 'Extracted Transactions',
        currentRoute: RouteNames.uploadDocument,
        body: LoadingIndicator(message: 'Loading extracted data...'),
      );
    }

    if (docState.extractedTransactions.isEmpty) {
      return ResponsiveLayout(
        title: 'Extracted Transactions',
        currentRoute: RouteNames.uploadDocument,
        body: EmptyState(
          title: 'No transactions extracted',
          message: 'Document parsing found zero records or needs manual review.',
          icon: Icons.find_in_page_outlined,
          onAction: () => context.go(RouteNames.uploadDocument),
          actionLabel: 'Upload Another Document',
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
              'Extracted Transactions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryText),
            ),
            Row(
              children: [
                TextButton(
                  onPressed: () => notifier.selectAll(true),
                  child: const Text('Select All'),
                ),
                TextButton(
                  onPressed: () => notifier.selectAll(false),
                  child: const Text('Deselect All'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: docState.extractedTransactions.length,
          itemBuilder: (ctx, idx) {
            final item = docState.extractedTransactions[idx];
            final date = DateFormatter.parseApiDate(item.transactionDate);

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: item.isDuplicate ? AppColors.expense.withOpacity(0.5) : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  Checkbox(
                    value: item.isSelected,
                    activeColor: AppColors.primaryPurple,
                    onChanged: (_) => notifier.toggleSelectTransaction(item.id),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              item.merchantName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            if (item.isDuplicate) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.expense.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'Possible Duplicate',
                                  style: TextStyle(fontSize: 10, color: AppColors.expense, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${DateFormatter.formatShort(date)} • Category: ${item.predictedCategoryName ?? "General"}',
                          style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    CurrencyFormatter.format(item.amount),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: item.transactionType == 'EXPENSE' ? AppColors.expense : AppColors.income,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 24),

        PrimaryButton(
          text: 'Save Selected Transactions',
          isLoading: _isConfirming,
          onPressed: _handleConfirm,
        ),
      ],
    );

    return ResponsiveLayout(
      title: 'Extracted Transactions',
      currentRoute: RouteNames.uploadDocument,
      body: content,
    );
  }
}
