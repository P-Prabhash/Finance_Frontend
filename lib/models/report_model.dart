class ReportModel {
  final String reportType;
  final int month;
  final int year;
  final String generatedAt;
  final String? pdfDownloadUrl;
  final Map<String, dynamic>? summaryData;

  ReportModel({
    required this.reportType,
    required this.month,
    required this.year,
    required this.generatedAt,
    this.pdfDownloadUrl,
    this.summaryData,
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      reportType: json['report_type']?.toString() ?? 'Monthly Summary',
      month: json['month'] != null
          ? (int.tryParse(json['month'].toString()) ?? DateTime.now().month)
          : DateTime.now().month,
      year: json['year'] != null
          ? (int.tryParse(json['year'].toString()) ?? DateTime.now().year)
          : DateTime.now().year,
      generatedAt: json['generated_at']?.toString() ?? DateTime.now().toIso8601String(),
      pdfDownloadUrl: json['pdf_url']?.toString(),
      summaryData: json['summary'] is Map ? (json['summary'] as Map).cast<String, dynamic>() : null,
    );
  }
}
