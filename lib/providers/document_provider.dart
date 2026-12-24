import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/storage/secure_storage.dart';
import '../models/document_model.dart';
import '../models/extracted_transaction_model.dart';
import '../services/document_service.dart';
import 'dashboard_provider.dart';
import 'transaction_provider.dart';
import 'analytics_provider.dart';
import 'budget_provider.dart';
import 'prediction_provider.dart';

class DocumentState {
  final bool isLoading;
  final double uploadProgress;
  final List<DocumentModel> userDocuments;
  final DocumentModel? currentDocument;
  final List<ExtractedTransactionModel> extractedTransactions;
  final String? processingStatus;
  final String? errorMessage;

  DocumentState({
    required this.isLoading,
    this.uploadProgress = 0.0,
    required this.userDocuments,
    this.currentDocument,
    required this.extractedTransactions,
    this.processingStatus,
    this.errorMessage,
  });

  DocumentState copyWith({
    bool? isLoading,
    double? uploadProgress,
    List<DocumentModel>? userDocuments,
    DocumentModel? currentDocument,
    List<ExtractedTransactionModel>? extractedTransactions,
    String? processingStatus,
    String? errorMessage,
  }) {
    return DocumentState(
      isLoading: isLoading ?? this.isLoading,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      userDocuments: userDocuments ?? this.userDocuments,
      currentDocument: currentDocument ?? this.currentDocument,
      extractedTransactions: extractedTransactions ?? this.extractedTransactions,
      processingStatus: processingStatus ?? this.processingStatus,
      errorMessage: errorMessage,
    );
  }
}

class DocumentNotifier extends StateNotifier<DocumentState> {
  final Ref ref;
  final DocumentService _service = DocumentService();
  final SecureStorageService _storage = SecureStorageService();

  DocumentNotifier(this.ref)
      : super(DocumentState(
          isLoading: false,
          userDocuments: [],
          extractedTransactions: [],
        )) {
    fetchUserDocuments();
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

  Future<void> fetchUserDocuments() async {
    final token = await _storage.getAccessToken();
    if (token == null || token.isEmpty) {
      state = state.copyWith(isLoading: false);
      return;
    }

    try {
      final docs = await _service.getUserDocuments();
      state = state.copyWith(userDocuments: docs);
    } catch (_) {}
  }

  Future<DocumentModel?> uploadDocumentBytes({
    required Uint8List bytes,
    required String fileName,
    String documentType = 'RECEIPT',
  }) async {
    state = state.copyWith(isLoading: true, uploadProgress: 0.0, errorMessage: null);
    try {
      final doc = await _service.uploadDocumentBytes(
        fileBytes: bytes,
        fileName: fileName,
        documentType: documentType,
        onProgress: (sent, total) {
          if (total > 0) {
            state = state.copyWith(uploadProgress: sent / total);
          }
        },
      );
      state = state.copyWith(isLoading: false, currentDocument: doc);
      await fetchExtractedData(doc.id);
      await fetchUserDocuments();
      return doc;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return null;
    }
  }

  Future<DocumentModel?> uploadDocumentPath({
    required String path,
    String documentType = 'RECEIPT',
  }) async {
    state = state.copyWith(isLoading: true, uploadProgress: 0.0, errorMessage: null);
    try {
      final doc = await _service.uploadDocumentPath(
        filePath: path,
        documentType: documentType,
        onProgress: (sent, total) {
          if (total > 0) {
            state = state.copyWith(uploadProgress: sent / total);
          }
        },
      );
      state = state.copyWith(isLoading: false, currentDocument: doc);
      await fetchExtractedData(doc.id);
      await fetchUserDocuments();
      return doc;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return null;
    }
  }

  Future<void> fetchExtractedData(int documentId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final res = await _service.getExtractedData(documentId);
      final doc = res['document'] as DocumentModel?;
      final list = res['extracted_transactions'] as List<ExtractedTransactionModel>;
      state = state.copyWith(
        isLoading: false,
        currentDocument: doc,
        extractedTransactions: list,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void toggleSelectTransaction(int id) {
    final updated = state.extractedTransactions.map((t) {
      if (t.id == id) {
        t.isSelected = !t.isSelected;
      }
      return t;
    }).toList();
    state = state.copyWith(extractedTransactions: updated);
  }

  void selectAll(bool select) {
    final updated = state.extractedTransactions.map((t) {
      t.isSelected = select;
      return t;
    }).toList();
    state = state.copyWith(extractedTransactions: updated);
  }

  Future<bool> confirmTransactions() async {
    if (state.currentDocument == null) return false;
    final selectedIds = state.extractedTransactions
        .where((t) => t.isSelected)
        .map((t) => t.id)
        .toList();

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _service.confirmExtractedTransactions(state.currentDocument!.id, selectedIds);
      state = state.copyWith(isLoading: false);
      await fetchUserDocuments();
      _invalidateRelatedProviders();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }
}

final documentProvider = StateNotifierProvider<DocumentNotifier, DocumentState>((ref) {
  return DocumentNotifier(ref);
});
