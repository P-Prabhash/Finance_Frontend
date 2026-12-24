import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../layouts/responsive_layout.dart';
import '../../routes/route_names.dart';
import '../../widgets/common/loading_indicator.dart';

class DocumentProcessingScreen extends StatelessWidget {
  final int documentId;

  const DocumentProcessingScreen({super.key, required this.documentId});

  @override
  Widget build(BuildContext context) {
    Widget content = Center(
      child: Card(
        elevation: 1,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const LoadingIndicator(message: 'Processing document with OCR & AI parsing...'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('${RouteNames.extractedTransactions}/$documentId'),
                child: const Text('View Extracted Transactions'),
              ),
            ],
          ),
        ),
      ),
    );

    return ResponsiveLayout(
      title: 'Processing Document',
      currentRoute: RouteNames.uploadDocument,
      body: content,
    );
  }
}
