import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/cv_simulator.dart';

// Les polices PDF par défaut ne gèrent pas tous les symboles typographiques.
String _clean(String s) => s
    .replaceAll('’', "'")
    .replaceAll('‘', "'")
    .replaceAll('“', '"')
    .replaceAll('”', '"')
    .replaceAll('–', '-')
    .replaceAll('—', '-')
    .replaceAll('•', '-')
    .replaceAll('…', '...');

Future<Uint8List> buildCvPdf(Cv cv) async {
  const accent = PdfColor.fromInt(0xFF1F4E79);
  const grey = PdfColor.fromInt(0xFF555555);

  final doc = pw.Document(title: 'CV - ${_clean(cv.displayName)}');

  pw.Widget section(String title, List<pw.Widget> children) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(height: 18),
        pw.Text(
          title.toUpperCase(),
          style: pw.TextStyle(
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
            color: accent,
            letterSpacing: 1.2,
          ),
        ),
        pw.Divider(color: PdfColors.grey400, thickness: 0.5),
        pw.SizedBox(height: 2),
        ...children,
      ],
    );
  }

  pw.Widget row(String left, String right) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 4),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Text(_clean(left),
              style: pw.TextStyle(
                  fontSize: 11, fontWeight: pw.FontWeight.bold)),
        ),
        if (right.isNotEmpty)
          pw.Text(_clean(right),
              style: const pw.TextStyle(fontSize: 10, color: grey)),
      ],
    ),
  );

  final summary = cv.summaryText;

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (context) => [
        pw.Text(
          _clean(cv.displayName),
          style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold),
        ),
        if (cv.title.isNotEmpty)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 4),
            child: pw.Text(_clean(cv.title),
                style: const pw.TextStyle(fontSize: 13, color: accent)),
          ),
        if (cv.objective.isNotEmpty)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 2),
            child: pw.Text(_clean(cv.objective),
                style: const pw.TextStyle(fontSize: 10, color: grey)),
          ),
        if (cv.contactLine.isNotEmpty)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 2),
            child: pw.Text(_clean(cv.contactLine),
                style: const pw.TextStyle(fontSize: 10, color: grey)),
          ),
        if (summary.isNotEmpty)
          section('Profil', [
            pw.Text(_clean(summary),
                style: const pw.TextStyle(fontSize: 11, lineSpacing: 3)),
          ]),
        if (cv.experiences.isNotEmpty)
          section('Expérience', [
            for (final e in cv.experiences)
              row('${e.role} - ${e.company}', e.period),
          ]),
        if (cv.educations.isNotEmpty)
          section('Formation', [
            for (final e in cv.educations)
              row(
                [e.degree, e.school].where((x) => x.isNotEmpty).join(' - '),
                e.detail,
              ),
          ]),
        if (cv.skills.isNotEmpty)
          section('Compétences', [
            pw.Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in cv.skills)
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: pw.BoxDecoration(
                      border:
                      pw.Border.all(color: PdfColors.grey500, width: 0.5),
                      borderRadius: pw.BorderRadius.circular(3),
                    ),
                    child: pw.Text(_clean(s),
                        style: const pw.TextStyle(fontSize: 10)),
                  ),
              ],
            ),
          ]),
        if (cv.showProjects && cv.projects.isNotEmpty)
          section('Projets', [
            for (final p in cv.projects)
              pw.Padding(
                padding: const pw.EdgeInsets.only(top: 4),
                child: pw.Text('- ${_clean(p)}',
                    style: const pw.TextStyle(fontSize: 11, lineSpacing: 3)),
              ),
          ]),
        if (cv.languages.isNotEmpty)
          section('Langues', [
            pw.Text(_clean(cv.languages.join('  |  ')),
                style: const pw.TextStyle(fontSize: 11)),
          ]),
      ],
    ),
  );

  return doc.save();
}