import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../models/certification.dart';
import '../providers/auth_provider.dart';
import '../providers/certifications_provider.dart';

const _ink = Color(0xff152445);
const _muted = Color(0xff607099);
const _teal = Color(0xff087b8b);
const _mist = Color(0xffedf2f8);

class MyCertificatesScreen extends StatelessWidget {
  const MyCertificatesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final certs = user == null
        ? const <CertificateRecord>[]
        : context.watch<CertificationsProvider>().certificatesFor(user.id);
    return Scaffold(
      backgroundColor: _mist,
      appBar: AppBar(
        backgroundColor: _mist,
        foregroundColor: _ink,
        title: const Text(
          'Mes certificats',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: certs.isEmpty
          ? const Center(child: Text('Aucun certificat obtenu pour le moment.'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: certs
                  .map(
                    (c) => Card(
                      color: Colors.white,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: const BorderSide(color: Color(0xffdce4f1)),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xffddf2f4),
                          child: Icon(
                            Icons.workspace_premium_rounded,
                            color: _teal,
                          ),
                        ),
                        title: Text(c.certificationTitle),
                        subtitle: Text(
                          '${c.score}% • ${_date(c.obtainedAt)}\nID ${c.id}',
                          style: const TextStyle(color: _muted, height: 1.5),
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          tooltip: 'Télécharger PDF',
                          icon: const Icon(
                            Icons.download_rounded,
                            color: _teal,
                          ),
                          onPressed: () => _download(c),
                        ),
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (d) => AlertDialog(
                            title: const Text('Vérification locale'),
                            content: Text(
                              'Identifiant : ${c.id}\nTitulaire : ${c.candidateName}\nCertification : ${c.certificationTitle}\nScore : ${c.score}%\nDate : ${_date(c.obtainedAt)}\n\nEn mode démonstration, cet identifiant est vérifiable uniquement sur cet appareil.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(d),
                                child: const Text('Fermer'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
    );
  }

  Future<void> _download(CertificateRecord c) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        build: (_) => pw.Center(
          child: pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(36),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(
                color: const PdfColor(0.12, 0.25, 0.55),
                width: 3,
              ),
            ),
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Text(
                  'STAGECONNECT',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: const PdfColor(0.12, 0.25, 0.55),
                  ),
                ),
                pw.SizedBox(height: 24),
                pw.Text(
                  'CERTIFICAT DE RÉUSSITE',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 24),
                pw.Text(
                  'Ce certificat est décerné à',
                  style: const pw.TextStyle(fontSize: 14),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  c.candidateName,
                  style: pw.TextStyle(
                    fontSize: 26,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 14),
                pw.Text(
                  'pour avoir réussi la certification',
                  style: const pw.TextStyle(fontSize: 14),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  c.certificationTitle,
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 18),
                pw.Text(
                  'Score : ${c.score}%  •  Obtenu le ${_date(c.obtainedAt)}',
                ),
                pw.SizedBox(height: 22),
                pw.Text(
                  'Identifiant : ${c.id}',
                  style: const pw.TextStyle(fontSize: 11),
                ),
                pw.SizedBox(height: 12),
                pw.Text(
                  'Mode démonstration — certificat stocké localement, sans vérification en ligne.',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await Printing.sharePdf(
      bytes: await doc.save(),
      filename: 'certificat-${c.id}.pdf',
    );
  }

  static String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}
