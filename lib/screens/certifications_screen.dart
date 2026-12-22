import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/certification.dart';
import '../providers/auth_provider.dart';
import '../providers/certifications_provider.dart';
import 'certification_quiz_screen.dart';
import 'my_certificates_screen.dart';

const _ink = Color(0xff152445);
const _muted = Color(0xff607099);
const _teal = Color(0xff087b8b);
const _mist = Color(0xffedf2f8);

class CertificationsScreen extends StatelessWidget {
  const CertificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CertificationsProvider>();
    return Scaffold(
      backgroundColor: _mist,
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null
          ? Center(child: Text(provider.error!))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Certifications',
                        style: TextStyle(
                          color: _ink,
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Mes certificats',
                      icon: const Icon(Icons.workspace_premium_outlined),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MyCertificatesScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                const Text(
                  'Valide tes compétences avec un quiz.',
                  style: TextStyle(color: _muted, fontSize: 14),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _ink,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.workspace_premium_rounded,
                        color: Color(0xffa9e0e4),
                        size: 30,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Fais reconnaître tes acquis',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Réussis un test pour obtenir ton certificat PDF.',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ...provider.certifications.map(
                  (c) => _CertificationCard(certification: c),
                ),
              ],
            ),
    );
  }
}

class _CertificationCard extends StatelessWidget {
  final Certification certification;
  const _CertificationCard({required this.certification});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<CertificationsProvider>();
    final user = context.watch<AuthProvider>().currentUser;
    final attempts = user == null
        ? 0
        : p.attemptsFor(certification.id, user.id);
    final disabled = attempts >= certification.maxAttempts;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xffdce4f1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              certification.title,
              style: const TextStyle(
                color: _ink,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              certification.description,
              style: const TextStyle(color: _muted, height: 1.4),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                _InfoChip(
                  icon: Icons.signal_cellular_alt_rounded,
                  label: certification.difficulty,
                ),
                _InfoChip(
                  icon: Icons.schedule_rounded,
                  label: '${certification.durationMinutes} min',
                ),
                _InfoChip(
                  icon: Icons.check_circle_outline_rounded,
                  label: '${certification.passingScore}% requis',
                ),
              ],
            ),
            Text(
              'Compétences : ${certification.skills.join(' • ')}',
              style: const TextStyle(color: _muted, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.replay_rounded, size: 17, color: _teal),
                const SizedBox(width: 5),
                Text(
                  'Tentatives : $attempts/${certification.maxAttempts}',
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: disabled
                    ? null
                    : () => _start(context, certification),
                style: FilledButton.styleFrom(
                  backgroundColor: _teal,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  disabled ? 'Limite atteinte' : 'Voir et passer le quiz',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _start(BuildContext context, Certification c) async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(c.title),
        content: Text(
          '${c.description}\n\n${c.questions.length} questions • ${c.durationMinutes} minutes • ${c.passingScore}% requis\n\nCompétences : ${c.skills.join(', ')}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Retour'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Commencer'),
          ),
        ],
      ),
    );
    if (accepted == true && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CertificationQuizScreen(
            certification: c,
            userId: user.id,
            candidateName: user.name,
          ),
        ),
      );
    }
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: const Color(0xffedf2f8),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: _teal),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: _ink,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
