class DocumentModel {
  final int id;
  final int userId;
  final String documentName;
  final String documentType; // 'PDF_STATEMENT' or 'RECEIPT'
  final String? filePath;
  final int? fileSize;
  final String status; // 'QUEUED', 'PROCESSING', 'COMPLETED', 'FAILED'
  final int extractedCount;
  final String? errorMessage;
  final String createdAt;

  DocumentModel({
    required this.id,
    required this.userId,
    required this.documentName,
    required this.documentType,
    this.filePath,
    this.fileSize,
    required this.status,
    this.extractedCount = 0,
    this.errorMessage,
    required this.createdAt,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      userId: json['user_id'] is int ? json['user_id'] : int.parse((json['user_id'] ?? 0).toString()),
      documentName: json['document_name'] ?? json['filename'] ?? json['name'] ?? 'Document',
      documentType: json['document_type'] ?? json['doc_type'] ?? 'RECEIPT',
      filePath: json['file_path'],
      fileSize: json['file_size'] != null ? (json['file_size'] is int ? json['file_size'] : int.parse(json['file_size'].toString())) : null,
      status: (json['status'] ?? 'COMPLETED').toString().toUpperCase(),
      extractedCount: json['extracted_count'] ?? json['extracted_transactions_count'] ?? 0,
      errorMessage: json['error_message'],
      createdAt: json['created_at']?.toString() ?? DateTime.now().toIso8601String(),
    );
  }
}
