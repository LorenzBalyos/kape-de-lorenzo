import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../data.dart';
import '../services/receipt_pdf.dart';
import '../theme.dart';

/// Shows the real PDF invoice with Print and Share / Save buttons.
class ReceiptPdfScreen extends StatelessWidget {
  const ReceiptPdfScreen({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF3A2A22),
      appBar: AppBar(
        backgroundColor: AppColors.espresso,
        foregroundColor: AppColors.cream,
        title: Text('Sales Invoice', style: serif(20, color: AppColors.cream)),
        centerTitle: true,
      ),
      body: Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: AppColors.caramel,
                onPrimary: Colors.white,
              ),
        ),
        child: PdfPreview(
          build: (_) => buildReceiptPdf(order),
          initialPageFormat: PdfPageFormat.roll80,
          canChangePageFormat: false,
          canChangeOrientation: false,
          canDebug: false,
          allowPrinting: true,
          allowSharing: true,
          pdfFileName: receiptFileName(order),
          maxPageWidth: 380,
          previewPageMargin: const EdgeInsets.all(16),
          scrollViewDecoration: const BoxDecoration(color: Color(0xFF3A2A22)),
          pdfPreviewPageDecoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 18)],
          ),
          loadingWidget: const CircularProgressIndicator(color: AppColors.caramel),
        ),
      ),
    );
  }
}
