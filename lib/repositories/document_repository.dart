import 'dart:typed_data';
import '../models/document_model.dart';
import '../services/document_service.dart';

class DocumentRepository {
  final DocumentService _documentService = DocumentService();

  Future<DocumentModel> uploadBytes({
    required Uint8List bytes,
    required String fileName,
    String documentType = 'RECEIPT',
    void Function(int count, int total)? onProgress,
  }) =>
      _documentService.uploadDocumentBytes(
        fileBytes: bytes,
        fileName: fileName,
        documentType: documentType,
        onProgress: onProgress,
      );

  Future<List<DocumentModel>> getUserDocuments() =>
      _documentService.getUserDocuments();

  Future<Map<String, dynamic>> getExtractedData(int id) =>
      _documentService.getExtractedData(id);

  Future<Map<String, dynamic>> confirmExtracted(int id, List<int> confirmedIds) =>
      _documentService.confirmExtractedTransactions(id, confirmedIds);
}
