import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/constants/app_colors.dart';
import '../../layouts/responsive_layout.dart';
import '../../providers/scanner_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/common/custom_text_field.dart';

import 'camera_access.dart';

class BarcodeScannerScreen extends ConsumerStatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  ConsumerState<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends ConsumerState<BarcodeScannerScreen>
    with WidgetsBindingObserver {
  final _controller = MobileScannerController(
    autoStart: false,
    facing: CameraFacing.back,
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  final _manualCodeController = TextEditingController();
  bool _isProcessing = false;
  bool _attached = false;
  bool _visible = false;
  bool _foreground = true;
  bool _requestPermission = true;
  bool _settings = false;
  bool _busy = false;
  String? _error;

  bool get _active => mounted && _attached && _foreground && _visible && !_isProcessing;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    _foreground = state == null || state == AppLifecycleState.resumed;
    _controller.addListener(_refresh);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _attached = true;
      if (_active) _sync();
    });
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = ModalRoute.isCurrentOf(context) ?? true;
    if (_visible == visible) return;
    _visible = visible;
    if (_attached) _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final resumed = state == AppLifecycleState.resumed;
    if (_foreground == resumed) return;
    _foreground = resumed;
    if (_attached) _sync();
  }

  Future<void> _stop() async {
    await _controller.stop();
    debugPrint('Barcode scanner stopped');
  }

  Future<void> _diagnostics() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await const MethodChannel('finance_tracker/camera').invokeMethod<void>('observe');
    } on PlatformException catch (error) {
      debugPrint('Camera diagnostics: ${error.code} ${error.message} ${error.details}');
    } on MissingPluginException catch (error) {
      debugPrint('Camera diagnostics unavailable: $error');
    }
  }

  void _failure(Object error) {
    if (error is MobileScannerException) {
      debugPrint('Scanner: ${error.errorCode.name} '
          '${error.errorDetails?.code} ${error.errorDetails?.message} '
          'details=${error.errorDetails?.details}');
    } else {
      debugPrint('Scanner: ${error.runtimeType} $error');
    }
    if (!mounted) return;
    setState(() {
      _settings = error is MobileScannerException &&
          error.errorCode == MobileScannerErrorCode.permissionDenied;
      _error = _settings ? 'Allow camera access in settings.'
          : 'Could not start the camera (${error is MobileScannerException ? error.errorDetails?.code ?? error.errorCode.name : error.runtimeType}).';
    });
  }

  Future<void> _sync() async {
    try {
      await CameraAccess.run(() async {
        if (!mounted) return;
        if (!_active) {
          await CameraAccess.release(_stop);
          return;
        }
        if (_controller.value.isRunning) return;
        final request = _requestPermission;
        _requestPermission = false;
        final status = await CameraAccess.permission(request: request);
        if (!mounted) return;
        if (!status.isGranted) {
          setState(() {
            _settings = _settings || status.isPermanentlyDenied || status.isRestricted;
            _error = 'Camera permission is required to scan barcodes.';
          });
          return;
        }
        if (!_active) return;
        setState(() {
          _settings = false;
          _error = null;
        });
        await CameraAccess.claim(_stop);
        if (!_active) {
          await CameraAccess.release(_stop);
          return;
        }
        debugPrint('Starting rear barcode camera');
        unawaited(_diagnostics());
        await _controller.start();
        debugPrint('Scanner running=${_controller.value.isRunning} '
            'direction=${_controller.value.cameraDirection.name}');
        if (!_active) {
          await CameraAccess.release(_stop);
          return;
        }
        final error = _controller.value.error;
        if (error != null) _failure(error);
      });
    } catch (error, stack) {
      debugPrintStack(stackTrace: stack);
      _failure(error);
    }
  }

  Future<void> _control({required bool flash}) async {
    if (_busy || !_active || !_controller.value.isRunning) return;
    setState(() => _busy = true);
    try {
      await CameraAccess.run(() async {
        if (!_active) return;
        if (flash) {
          await _controller.toggleTorch();
        } else {
          await _controller.switchCamera();
          final error = _controller.value.error;
          if (error != null) _failure(error);
        }
      });
    } catch (error) {
      debugPrint('Scanner control failed: $error');
      if (mounted && _controller.value.isRunning) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera control unavailable.')),
        );
      } else {
        _failure(error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.removeListener(_refresh);
    _visible = false;
    unawaited(CameraAccess.run(() async {
      try {
        await CameraAccess.release(_stop);
      } finally {
        await _controller.dispose();
      }
    }));
    _manualCodeController.dispose();
    super.dispose();
  }

  Future<void> _handleBarcodeDetected(String barcode) async {
    final code = barcode.trim();
    if (_isProcessing || code.isEmpty || ref.read(scannerProvider).isLoading) return;
    setState(() => _isProcessing = true);
    await _sync();
    if (!mounted) return;
    final product = await ref.read(scannerProvider.notifier).processBarcode(code);
    if (!mounted) return;
    context.go(product != null && product.id > 0
        ? RouteNames.scannedProduct : RouteNames.registerProduct);
  }

  void _showManualEntryBottomSheet(BuildContext context) {
    if (_isProcessing) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20.0,
            right: 20.0,
            top: 20.0,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20.0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Manual Barcode Entry', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Barcode Number',
                hint: 'e.g. 8902345678901',
                controller: _manualCodeController,
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.qr_code, size: 20, color: AppColors.secondaryText),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryPurple,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  final code = _manualCodeController.text.trim();
                  if (code.isNotEmpty && !_isProcessing) {
                    Navigator.of(ctx).pop();
                    _handleBarcodeDetected(code);
                  }
                },
                child: const Text('Search Product', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final camera = _controller.value;
    final ready = _active && _error == null && camera.isRunning && !_busy && !_isProcessing;

    Widget cameraWidget = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 1.0,
        child: Stack(
          alignment: Alignment.center,
          children: [
            MobileScanner(
              controller: _controller,
              useAppLifecycleState: false,
              placeholderBuilder: (_) => _error == null && !_isProcessing
                  ? const Center(child: CircularProgressIndicator())
                  : const SizedBox.shrink(),
              errorBuilder: (_, _) => const SizedBox.shrink(),
              onDetectError: (error, stack) {
                debugPrint('Scanner detection failed: $error');
              },
              onDetect: (capture) {
                if (!_active || !_controller.value.isRunning || _busy) return;
                final barcodes = capture.barcodes;
                if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
                  _handleBarcodeDetected(barcodes.first.rawValue!);
                }
              },
            ),
            if (_error != null && !_isProcessing)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    TextButton(
                      onPressed: () {
                        if (_settings) {
                          openAppSettings();
                        } else {
                          setState(() => _error = null);
                          _requestPermission = true;
                          _sync();
                        }
                      },
                      child: Text(_settings ? 'Open Settings' : 'Retry Camera'),
                    ),
                  ],
                ),
              )
            else if (_isProcessing)
              const Center(child: CircularProgressIndicator())
            else
              Container(
                width: 220,
                height: 140,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primaryPurple, width: 3),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
          ],
        ),
      ),
    );

    Widget content = SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Card(
            elevation: 1,
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  cameraWidget,
                  const SizedBox(height: 16),

                  // Controls Row (Flashlight & Switch Camera)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Icon(
                          camera.torchState == TorchState.on ? Icons.flash_on : Icons.flash_off,
                          color: AppColors.primaryPurple,
                          size: 24,
                        ),
                        onPressed: ready && camera.torchState != TorchState.unavailable
                            ? () => _control(flash: true) : null,
                      ),
                      const SizedBox(width: 24),
                      IconButton(
                        icon: const Icon(Icons.flip_camera_ios, color: AppColors.primaryPurple, size: 24),
                        onPressed: ready && (camera.availableCameras ?? 2) > 1
                            ? () => _control(flash: false) : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  const Text(
                    'Align the product barcode within the frame',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.border, height: 1),
                  const SizedBox(height: 16),

                  // Enter Barcode Manually Outlined Button
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryPurple,
                      side: const BorderSide(color: AppColors.primaryPurple, width: 1.2),
                      minimumSize: const Size(double.infinity, 46),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.keyboard_outlined, size: 20),
                    label: const Text('Enter Barcode Manually', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    onPressed: () => _showManualEntryBottomSheet(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return ResponsiveLayout(
      title: 'Scan Barcode',
      currentRoute: RouteNames.barcodeScanner,
      body: content,
    );
  }
}
