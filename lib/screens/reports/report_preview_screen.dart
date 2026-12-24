import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import '../../layouts/responsive_layout.dart';
import '../../routes/route_names.dart';

class ReportPreviewScreen extends StatelessWidget {
  final Uint8List? pdfBytes;

  const ReportPreviewScreen({super.key, this.pdfBytes});

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (pdfBytes == null) {
      content = const Center(child: Text('No PDF file data provided for preview.'));
    } else {
      content = PDFView(
        pdfData: pdfBytes,
        enableSwipe: true,
        swipeHorizontal: false,
        autoSpacing: false,
        pageFling: false,
      );
    }

    return ResponsiveLayout(
      title: 'Report Preview',
      currentRoute: RouteNames.reports,
      body: content,
    );
  }
}
