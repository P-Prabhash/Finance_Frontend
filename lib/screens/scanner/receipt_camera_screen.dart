import 'package:permission_handler/permission_handler.dart';
import 'camera_access.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../layouts/responsive_layout.dart';
import '../../providers/document_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/common/primary_button.dart';

class ReceiptCameraScreen extends ConsumerStatefulWidget {
  const ReceiptCameraScreen({super.key});

  @override
  ConsumerState<ReceiptCameraScreen> createState() => _ReceiptCameraScreenState();
}

class _ReceiptCameraScreenState extends ConsumerState<ReceiptCameraScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  Future<void> _pick(ImageSource source) async {
    if (_isUploading) return;
    setState(() => _isUploading = true);
    try {
      final image = await CameraAccess.run(() async {
        if (!mounted) return null;
        if (source == ImageSource.camera) {
          await CameraAccess.release();
          if (!mounted) return null;
          final status = await CameraAccess.permission(request: true);
          if (!mounted) return null;
          if (!status.isGranted) {
            final blocked = status.isPermanentlyDenied || status.isRestricted;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: const Text('Camera access is required to capture a receipt.'),
              action: blocked
                  ? SnackBarAction(label: 'Open Settings', onPressed: openAppSettings)
                  : null,
            ));
            return null;
          }
        }
        if (!mounted || ModalRoute.of(context)?.isCurrent != true) return null;
        return _picker.pickImage(source: source, preferredCameraDevice: CameraDevice.rear);
      });
      if (!mounted || image == null) return;
      final bytes = await image.readAsBytes();
      if (!mounted) return;
      final doc = await ref.read(documentProvider.notifier).uploadDocumentBytes(
        bytes: bytes,
        fileName: image.name,
        documentType: 'RECEIPT',
      );
      if (mounted && doc != null) {
        context.go('${RouteNames.extractedTransactions}/${doc.id}');
      }
    } catch (error) {
      debugPrint('Receipt capture failed: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the receipt. Please try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Card(
          elevation: 1,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(28.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: AppColors.primaryPurple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.receipt_long, size: 36, color: AppColors.primaryPurple),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Capture Receipt or Bill',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Take a clear photo of your receipt to automatically extract transactions.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  text: 'Capture with Camera',
                  icon: Icons.camera_alt_outlined,
                  isLoading: _isUploading,
                  onPressed: () => _pick(ImageSource.camera),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _isUploading ? null : () => _pick(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('Choose from Gallery'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryPurple,
                    side: const BorderSide(color: AppColors.primaryPurple),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return ResponsiveLayout(
      title: 'Scan Receipt',
      currentRoute: RouteNames.receiptCamera,
      body: content,
    );
  }
}
