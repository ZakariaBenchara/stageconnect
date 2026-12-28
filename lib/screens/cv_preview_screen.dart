import '../app_theme.dart';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../data/cv_simulator.dart';
import 'cv_pdf_builder.dart';

class CvPreviewScreen extends StatelessWidget {
  final Cv cv;

  const CvPreviewScreen({super.key, required this.cv});

  @override
  Widget build(BuildContext context) {
    final fileName =
        'cv_${cv.displayName.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}.pdf';

    return Scaffold(
      appBar: AppBar(title: const Text('Aperçu du CV')),
      body: PdfPreview(
        scrollViewDecoration: const BoxDecoration(color: Lagune.background),
        pdfPreviewPageDecoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [Lagune.shadow],
        ),
        actionBarTheme: const PdfActionBarTheme(
          backgroundColor: Lagune.primary,
          iconColor: Colors.white,
          elevation: 0,
        ),
        build: (format) => buildCvPdf(cv),
        pdfFileName: fileName,
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
      ),
    );
  }
}