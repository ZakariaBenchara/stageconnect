import '../app_theme.dart';
import '../widgets/lagune.dart';
import '../widgets/empty_state.dart';

import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../models/certification.dart';
import '../providers/auth_provider.dart';
import '../providers/certifications_provider.dart';

class MyCertificatesScreen extends StatelessWidget {
  const MyCertificatesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final certs = user == null
        ? const <CertificateRecord>[]
        : context.watch<CertificationsProvider>().certificatesFor(user.id);
    return Scaffold(
      appBar: const PageBar('Mes certificats'),
      body: SafeArea(
        child: certs.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: EmptyState(
                    icon: Icons.workspace_premium_outlined,
                    title: 'Aucun certificat',
                    message:
                        'Réussis un quiz pour retrouver ton certificat ici.',
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                children: [
                  for (final c in certs)
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: Lagune.panel(),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => showDialog<void>(
                            context: context,
                            builder: (d) => AlertDialog(
                              scrollable: true,
                              icon: const Icon(
                                Icons.verified_outlined,
                                size: 32,
                              ),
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

                          child: Padding(
                            padding: const EdgeInsets.all(17),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    const CircleAvatar(
                                      radius: 22,
                                      backgroundColor: Lagune.mint,
                                      child: Icon(
                                        Icons.workspace_premium_outlined,
                                        color: Lagune.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 11),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _date(c.obtainedAt),
                                            style: Lagune.eyebrow,
                                          ),
                                          Text(
                                            c.certificationTitle,
                                            style: Lagune.item,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    BadgeLabel('${c.score} %'),
                                  ],
                                ),
                                const SizedBox(height: 13),
                                Text(
                                  '${c.candidateName} · ${c.id}',
                                  style: Lagune.caption,
                                ),
                                const SizedBox(height: 14),
                                OutlinedButton.icon(
                                  onPressed: () => _download(c),
                                  icon: const Icon(
                                    Icons.download_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Télécharger PDF'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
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
              color: const PdfColor.fromInt(0xfffffdf6),
              borderRadius: pw.BorderRadius.circular(20),
              border: pw.Border.all(
                color: const PdfColor.fromInt(0xff007768),
                width: 2,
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
                    color: const PdfColor.fromInt(0xff007768),
                  ),
                ),
                pw.SizedBox(height: 24),
                pw.Text(
                  'CERTIFICAT DE RÉUSSITE',
                  style: pw.TextStyle(
                    fontSize: 22,
                    letterSpacing: 1.4,
                    color: const PdfColor.fromInt(0xff007768),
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
                    fontSize: 28,
                    color: const PdfColor.fromInt(0xff093e37),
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
