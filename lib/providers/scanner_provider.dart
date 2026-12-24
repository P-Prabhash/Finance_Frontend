import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';
import '../services/barcode_service.dart';
import '../services/product_service.dart';
import 'dashboard_provider.dart';
import 'transaction_provider.dart';
import 'analytics_provider.dart';
import 'budget_provider.dart';
import 'prediction_provider.dart';

class ScannerState {
  final bool isScanning;
  final bool isLoading;
  final String? scannedCode;
  final ProductModel? scannedProduct;
  final String? errorMessage;
  final bool isTorchOn;

  ScannerState({
    this.isScanning = true,
    this.isLoading = false,
    this.scannedCode,
    this.scannedProduct,
    this.errorMessage,
    this.isTorchOn = false,
  });

  ScannerState copyWith({
    bool? isScanning,
    bool? isLoading,
    String? scannedCode,
    ProductModel? scannedProduct,
    String? errorMessage,
    bool? isTorchOn,
  }) {
    return ScannerState(
      isScanning: isScanning ?? this.isScanning,
      isLoading: isLoading ?? this.isLoading,
      scannedCode: scannedCode ?? this.scannedCode,
      scannedProduct: scannedProduct ?? this.scannedProduct,
      errorMessage: errorMessage,
      isTorchOn: isTorchOn ?? this.isTorchOn,
    );
  }
}

class ScannerNotifier extends StateNotifier<ScannerState> {
  final Ref ref;
  final BarcodeService _barcodeService = BarcodeService();
  final ProductService _productService = ProductService();

  ScannerNotifier(this.ref) : super(ScannerState());

  void toggleTorch() {
    state = state.copyWith(isTorchOn: !state.isTorchOn);
  }

  void resetScanner() {
    state = ScannerState();
  }

  void _invalidateRelatedProviders() {
    try {
      ref.read(transactionProvider.notifier).fetchTransactions(page: 1);
    } catch (_) {}
    try {
      ref.read(dashboardProvider.notifier).refresh();
    } catch (_) {}
    try {
      ref.read(analyticsProvider.notifier).fetchAllAnalytics();
    } catch (_) {}
    try {
      ref.read(budgetProvider.notifier).fetchBudgets();
    } catch (_) {}
    try {
      ref.read(predictionProvider.notifier).fetchPredictions();
    } catch (_) {}
  }

  Future<ProductModel?> processBarcode(String code) async {
    if (state.isLoading) return null;
    state = state.copyWith(
      isScanning: false,
      isLoading: true,
      scannedCode: code,
      errorMessage: null,
    );

    try {
      final product = await _productService.lookupBarcode(code);
      if (product != null) {
        state = state.copyWith(isLoading: false, scannedProduct: product);
        return product;
      } else {
        final res = await _barcodeService.validateBarcode(code);
        final fallbackProduct = ProductModel(
          id: res['id'] ?? 0,
          barcode: code,
          productName: res['product_name'] ?? 'Scanned Item',
          brand: res['brand'],
          referencePrice: res['reference_price'] != null ? (res['reference_price'] as num).toDouble() : null,
        );
        state = state.copyWith(isLoading: false, scannedProduct: fallbackProduct);
        return fallbackProduct;
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return null;
    }
  }

  Future<bool> addBarcodeExpense({
    required String barcode,
    required double purchasePrice,
    int quantity = 1,
    String? merchantName,
    String paymentMode = 'CASH',
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _barcodeService.addBarcodeExpense(
        barcode: barcode,
        purchasePrice: purchasePrice,
        quantity: quantity,
        merchantName: merchantName,
        paymentMode: paymentMode,
      );
      state = state.copyWith(isLoading: false);
      _invalidateRelatedProviders();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> registerProduct({
    required String barcode,
    required String productName,
    String? brand,
    int? categoryId,
    double? referencePrice,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final product = await _productService.registerProduct(
        barcode: barcode,
        productName: productName,
        brand: brand,
        categoryId: categoryId,
        referencePrice: referencePrice,
      );
      state = state.copyWith(isLoading: false, scannedProduct: product);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }
}

final scannerProvider = StateNotifierProvider<ScannerNotifier, ScannerState>((ref) {
  return ScannerNotifier(ref);
});
