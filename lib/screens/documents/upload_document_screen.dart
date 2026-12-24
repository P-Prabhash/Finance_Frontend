import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../layouts/responsive_layout.dart';
import '../../providers/document_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/common/primary_button.dart';

class UploadDocumentScreen extends ConsumerStatefulWidget {
  const UploadDocumentScreen({super.key});

  @override
  ConsumerState<UploadDocumentScreen> createState() => _UploadDocumentScreenState();
}

class _UploadDocumentScreenState extends ConsumerState<UploadDocumentScreen> {
  String _docType = 'PDF_STATEMENT'; // 'PDF_STATEMENT' or 'RECEIPT'
  PlatformFile? _selectedFile;
  bool _isUploading = false;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _selectedFile = result.files.first;
      });
    }
  }

  Future<void> _handleExtract() async {
    if (_selectedFile == null) return;
    setState(() => _isUploading = true);

    final fileBytes = _selectedFile!.bytes;
    final fileName = _selectedFile!.name;

    if (fileBytes != null) {
      final doc = await ref.read(documentProvider.notifier).uploadDocumentBytes(
            bytes: fileBytes,
            fileName: fileName,
            documentType: _docType,
          );

      setState(() => _isUploading = false);
      if (doc != null && mounted) {
        context.go('${RouteNames.extractedTransactions}/${doc.id}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final docState = ref.watch(documentProvider);

    Widget content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 550),
        child: Card(
          elevation: 1,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Upload Statement or Receipt',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Supported formats: PDF, JPG, PNG (Bank Statements & Receipts)',
                  style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
                ),
                const SizedBox(height: 20),

                // Document Type selector
                Row(
                  children: [
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: RadioListTile<String>(
                          title: const Text('Bank Statement', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          value: 'PDF_STATEMENT',
                          groupValue: _docType,
                          onChanged: (val) => setState(() => _docType = val!),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: RadioListTile<String>(
                          title: const Text('Receipt / Bill', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          value: 'RECEIPT',
                          groupValue: _docType,
                          onChanged: (val) => setState(() => _docType = val!),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // File Upload Area
                InkWell(
                  onTap: _pickFile,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: AppColors.primaryPurple.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primaryPurple.withOpacity(0.3), width: 1.5),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.cloud_upload_outlined, size: 48, color: AppColors.primaryPurple),
                        const SizedBox(height: 12),
                        Text(
                          _selectedFile != null ? _selectedFile!.name : 'Click to select a file from your device',
                          style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryText),
                        ),
                        if (_selectedFile != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Size: ${(_selectedFile!.size / 1024).toStringAsFixed(1)} KB',
                            style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                if (_isUploading) ...[
                  LinearProgressIndicator(
                    value: docState.uploadProgress,
                    backgroundColor: AppColors.border,
                    color: AppColors.primaryPurple,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Uploading document...',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                  ),
                  const SizedBox(height: 16),
                ],

                PrimaryButton(
                  text: 'Extract Transactions',
                  isLoading: _isUploading,
                  onPressed: _selectedFile != null ? _handleExtract : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return ResponsiveLayout(
      title: 'Upload Statement',
      currentRoute: RouteNames.uploadDocument,
      body: content,
    );
  }
}
