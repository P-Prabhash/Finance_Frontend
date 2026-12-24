import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../config/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../models/document_model.dart';
import '../models/extracted_transaction_model.dart';

class DocumentService {
  final ApiClient _apiClient = ApiClient();

  Future<DocumentModel> uploadDocumentBytes({
    required Uint8List fileBytes,
    required String fileName,
    String documentType = 'RECEIPT',
    void Function(int count, int total)? onProgress,
  }) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(fileBytes, filename: fileName),
      'document_type': documentType,
    });

    final endpoint = documentType == 'RECEIPT'
        ? ApiEndpoints.scanReceipt
        : ApiEndpoints.documentUpload;

    final response = await _apiClient.post(
      endpoint,
      data: formData,
      onSendProgress: onProgress,
    );

    return DocumentModel.fromJson(response['data']);
  }

  Future<DocumentModel> uploadDocumentPath({
    required String filePath,
    String documentType = 'RECEIPT',
    void Function(int count, int total)? onProgress,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
      'document_type': documentType,
    });

    final endpoint = documentType == 'RECEIPT'
        ? ApiEndpoints.scanReceipt
        : ApiEndpoints.documentUpload;

    final response = await _apiClient.post(
      endpoint,
      data: formData,
      onSendProgress: onProgress,
    );

    return DocumentModel.fromJson(response['data']);
  }

  Future<List<DocumentModel>> getUserDocuments() async {
    final response = await _apiClient.get(ApiEndpoints.documents);
    if (response['data'] != null && response['data'] is List) {
      return (response['data'] as List)
          .map((item) => DocumentModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<DocumentModel> getDocumentStatus(int id) async {
    final response = await _apiClient.get('${ApiEndpoints.documents}/$id/status');
    return DocumentModel.fromJson(response['data']);
  }

  Future<Map<String, dynamic>> getExtractedData(int id) async {
    final response = await _apiClient.get('${ApiEndpoints.documents}/$id/extracted-data');
    final data = response['data'] ?? {};
    final doc = data['document'] != null ? DocumentModel.fromJson(data['document']) : null;
    final extracted = (data['extracted_transactions'] as List? ?? [])
        .map((item) => ExtractedTransactionModel.fromJson(item as Map<String, dynamic>))
        .toList();
    return {
      'document': doc,
      'extracted_transactions': extracted,
    };
  }

  Future<Map<String, dynamic>> confirmExtractedTransactions(
    int documentId,
    List<int> confirmedIds,
  ) async {
    final response = await _apiClient.post(
      '${ApiEndpoints.documents}/$documentId/confirm',
      data: {'confirmed_transaction_ids': confirmedIds},
    );
    return response['data'] ?? {};
  }

  Future<void> deleteDocument(int id) async {
    await _apiClient.delete('${ApiEndpoints.documents}/$id');
  }
}
