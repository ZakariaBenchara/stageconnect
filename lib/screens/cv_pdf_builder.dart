import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/cv_simulator.dart';

// Les polices PDF par défaut ne gèrent pas tous les symboles typographiques.
String _clean(String s) => s
    .replaceAll(RegExp('[’‘]'), "'")
    .replaceAll(RegExp('[–—]'), '-')
    .replaceAll('œ', 'oe')
    .replaceAll(RegExp(r'[^\n\x20-\x7E\u00A0-\u00FF]'), '');

Future<Uint8List> buildCvPdf(Cv cv) async {
  const accent = PdfColor.fromInt(0xFF1F4E79);
  const grey = PdfColor.fromInt(0xFF555555);

  pw.Widget text(String s,
      {double size = 11.5, PdfColor? color, bool bold = false}) =>
      pw.Text(_clean(s),
          style: pw.TextStyle(
              fontSize: size,
              color: color,
              lineSpacing: 3,
              fontWeight: bold ? pw.FontWeight.bold : null));

  List<pw.Widget> section(String title, List<pw.Widget> children) => [
    if (children.isNotEmpty) ...[
      pw.NewPage(freeSpace: 70),
      pw.SizedBox(height: 20),
      text(title.toUpperCase(), color: accent, bold: true),
      pw.Divider(color: accent, thickness: 0.7),
      ...children,
    ],
  ];
  
  List<pw.Widget> bullets(List<String> items) => [
    for (final x in items)
      pw.Padding(
          padding: const pw.EdgeInsets.only(top: 4), child: text('- $x')),
  ];

  List<pw.Widget> line(List<String> items) =>
      [if (items.isNotEmpty) text(items.join(', '))];

  final doc = pw.Document(title: 'CV - ${_clean(cv.displayName)}');

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(44),
      build: (_) => [
      text(cv.displayName, size: 28, bold: true),
      text(cv.title, size: 14, color: accent),
      text(cv.contactLine, size: 10, color: grey),
      ...section('Profil',
          [if (cv.summaryText.isNotEmpty) text(cv.summaryText)]),
      ...section('Formation', [
        for (final e in cv.educations) ...[
          text([e.degree, e.school].where((x) => x.isNotEmpty).join(' - '),
              bold: true),
          if (e.detail.isNotEmpty) text(e.detail, color: grey),
          pw.SizedBox(height: 6),
        ],
      ]),
      ...section('Expérience', [
        for (final e in cv.experiences) ...[
          text('${e.role} - ${e.company}', bold: true),
          if (e.period.isNotEmpty) text(e.period, color: grey),
          ...bullets(e.missions),
          pw.SizedBox(height: 8),
        ],
      ]),
      ...section('Projets', cv.showProjects ? bullets(cv.projects) : []),
      ...section('Compétences techniques', line(cv.skills)),
      ...section('Qualités', line(cv.qualities)),
      ...section('Langues', line(cv.languages)),
      ...section('Certifications', bullets(cv.certifications)),
      ...section('Vie associative', bullets(cv.activities)),
      ...section('Centres d’intérêt', line(cv.interests)),
    ],
  ));
  return doc.save();
}