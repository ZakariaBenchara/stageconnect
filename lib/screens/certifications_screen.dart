import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../widgets/lagune.dart';
import '../models/certification.dart';
import '../providers/auth_provider.dart';
import '../providers/certifications_provider.dart';
import 'certification_quiz_screen.dart';
import 'my_certificates_screen.dart';

class CertificationsScreen extends StatelessWidget {
  const CertificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CertificationsProvider>();
    final user = context.watch<AuthProvider>().currentUser;
    final count = user == null ? 0 : provider.certificatesFor(user.id).length;
    final pad = Lagune.inset(context);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null
          ? Center(child: Text(provider.error!))
          : ListView(
              padding: EdgeInsets.fromLTRB(pad, 22, pad, 28),
              children: [
                const Text('Certifications', style: Lagune.heading),
                const SizedBox(height: 16),
                FilledButton.tonal(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MyCertificatesScreen(),
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: Lagune.mint,
                    foregroundColor: Lagune.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.workspace_premium_outlined, size: 21),
                      const SizedBox(width: 10),
                      Expanded(child: Text('Mes certificats ($count)')),
                      const Icon(Icons.chevron_right_rounded, size: 19),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Quiz disponibles', style: Lagune.title),
                const SizedBox(height: 12),
                ...provider.certifications.map(
                  (c) => _CertificationCard(certification: c),
                ),
              ],
            ),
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
    final java = certification.id == 'java-basic';
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(17),
      decoration: Lagune.panel().copyWith(
        gradient: LinearGradient(
          colors: [
            java ? const Color(0xfffff6e9) : const Color(0xffe4f6f3),
            Colors.white,
          ],
          begin: Alignment.topLeft,
          end: Alignment.center,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: java ? const Color(0xffffead9) : Lagune.mint,
                child: Icon(
                  java ? Icons.coffee_outlined : Icons.layers_outlined,
                  color: java ? const Color(0xffb34b1c) : Lagune.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      certification.difficulty.toUpperCase(),
                      style: Lagune.eyebrow,
                    ),
                    Text(
                      certification.title,
                      style: Lagune.title.copyWith(fontSize: 18),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(certification.description, style: Lagune.text),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 7,
            children: [
              BadgeLabel(
                '${certification.durationMinutes} min',
                icon: Icons.timer_outlined,
              ),
              BadgeLabel('${certification.questions.length} questions'),
              BadgeLabel('Seuil ${certification.passingScore} %'),
            ],
          ),
          const SizedBox(height: 12),
          Text(certification.skills.join('  ·  '), style: Lagune.caption),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < certification.maxAttempts; i++)
                Container(
                  width: 16,
                  height: 5,
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: i < attempts ? Lagune.primary : Lagune.line,
                  ),
                ),
              const SizedBox(width: 5),
              Text(
                '$attempts / ${certification.maxAttempts} essais',
                style: Lagune.caption,
              ),
            ],
          ),
          const SizedBox(height: 15),
          OutlinedButton.icon(
            onPressed: disabled ? null : () => _start(context, certification),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward_rounded, size: 17),
            label: Text(
              disabled ? 'Limite atteinte' : 'Voir et passer le quiz',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _start(BuildContext context, Certification c) async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        scrollable: true,
        icon: const Icon(Icons.school_outlined, size: 32),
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