import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../layouts/responsive_layout.dart';
import '../../providers/document_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/status_badge.dart';

class DocumentHistoryScreen extends ConsumerWidget {
  const DocumentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docState = ref.watch(documentProvider);
    final docs = docState.userDocuments;

    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Document History',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            ElevatedButton.icon(
              onPressed: () => context.go(RouteNames.uploadDocument),
              icon: const Icon(Icons.upload_file, size: 18),
              label: const Text('Upload New'),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (docs.isEmpty)
          EmptyState(
            title: 'No document history',
            message: 'Uploaded bank statements and receipts will appear here.',
            icon: Icons.folder_open_outlined,
            onAction: () => context.go(RouteNames.uploadDocument),
            actionLabel: 'Upload Document',
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: docs.length,
            itemBuilder: (ctx, idx) {
              final doc = docs[idx];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.picture_as_pdf, color: AppColors.primaryPurple, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(doc.documentName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 2),
                          Text('Extracted: ${doc.extractedCount} records', style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                        ],
                      ),
                    ),
                    StatusBadge.document(doc.status),
                  ],
                ),
              );
            },
          ),
      ],
    );

    return ResponsiveLayout(
      title: 'Document History',
      currentRoute: RouteNames.uploadDocument,
      body: content,
    );
  }
}
