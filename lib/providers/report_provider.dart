import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/report_service.dart';

class ReportState {
  final bool isLoading;
  final bool isGeneratingPdf;
  final String selectedReportType;
  final int selectedMonth;
  final int selectedYear;
  final String? startDate;
  final String? endDate;
  final Map<String, dynamic>? summaryData;
  final Uint8List? pdfBytes;
  final String? errorMessage;

  ReportState({
    required this.isLoading,
    required this.isGeneratingPdf,
    required this.selectedReportType,
    required this.selectedMonth,
    required this.selectedYear,
    this.startDate,
    this.endDate,
    this.summaryData,
    this.pdfBytes,
    this.errorMessage,
  });

  ReportState copyWith({
    bool? isLoading,
    bool? isGeneratingPdf,
    String? selectedReportType,
    int? selectedMonth,
    int? selectedYear,
    String? startDate,
    String? endDate,
    Map<String, dynamic>? summaryData,
    Uint8List? pdfBytes,
    String? errorMessage,
  }) {
    return ReportState(
      isLoading: isLoading ?? this.isLoading,
      isGeneratingPdf: isGeneratingPdf ?? this.isGeneratingPdf,
      selectedReportType: selectedReportType ?? this.selectedReportType,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      selectedYear: selectedYear ?? this.selectedYear,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      summaryData: summaryData ?? this.summaryData,
      pdfBytes: pdfBytes ?? this.pdfBytes,
      errorMessage: errorMessage,
    );
  }
}

class ReportNotifier extends StateNotifier<ReportState> {
  final ReportService _service = ReportService();

  ReportNotifier()
      : super(ReportState(
          isLoading: false,
          isGeneratingPdf: false,
          selectedReportType: 'monthly_summary',
          selectedMonth: DateTime.now().month,
          selectedYear: DateTime.now().year,
        )) {
    fetchReportSummary();
  }

  void setReportType(String type) {
    state = state.copyWith(selectedReportType: type);
    fetchReportSummary();
  }

  void setMonthYear(int month, int year) {
    state = state.copyWith(
      selectedMonth: month,
      selectedYear: year,
      startDate: null,
      endDate: null,
    );
    fetchReportSummary();
  }

  void setCustomDateRange(String? start, String? end) {
    state = state.copyWith(
      startDate: start,
      endDate: end,
    );
    fetchReportSummary();
  }

  Future<void> fetchReportSummary() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final data = await _service.getReportSummaryData(
        reportType: state.selectedReportType,
        month: state.selectedMonth,
        year: state.selectedYear,
        startDate: state.startDate,
        endDate: state.endDate,
      );
      state = state.copyWith(isLoading: false, summaryData: data);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<Uint8List?> generatePdfBytes() async {
    state = state.copyWith(isGeneratingPdf: true, errorMessage: null);
    try {
      final bytes = await _service.downloadPdfReport(
        reportType: state.selectedReportType,
        month: state.selectedMonth,
        year: state.selectedYear,
        startDate: state.startDate,
        endDate: state.endDate,
      );
      state = state.copyWith(isGeneratingPdf: false, pdfBytes: bytes);
      return bytes;
    } catch (e) {
      state = state.copyWith(isGeneratingPdf: false, errorMessage: e.toString());
      return null;
    }
  }

  void refresh() {
    fetchReportSummary();
  }
}

final reportProvider = StateNotifierProvider<ReportNotifier, ReportState>((ref) {
  return ReportNotifier();
});
