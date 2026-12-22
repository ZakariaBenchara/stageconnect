import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/certification.dart';
import '../providers/certifications_provider.dart';
import 'my_certificates_screen.dart';

const _ink = Color(0xff152445);
const _muted = Color(0xff607099);
const _teal = Color(0xff087b8b);
const _mist = Color(0xffedf2f8);

class CertificationQuizScreen extends StatefulWidget {
  final Certification certification;
  final String userId;
  final String candidateName;
  const CertificationQuizScreen({
    super.key,
    required this.certification,
    required this.userId,
    required this.candidateName,
  });
  @override
  State<CertificationQuizScreen> createState() =>
      _CertificationQuizScreenState();
}

class _CertificationQuizScreenState extends State<CertificationQuizScreen> {
  final Map<int, Set<String>> answers = {};
  Timer? timer;
  late int seconds;
  bool submitting = false;
  @override
  void initState() {
    super.initState();
    seconds = widget.certification.durationMinutes * 60;
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (seconds <= 1) {
        seconds = 0;
        _submit();
      } else {
        seconds--;
      }
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _mist,
    appBar: AppBar(
      backgroundColor: _mist,
      foregroundColor: _ink,
      title: Text(widget.certification.title),
      automaticallyImplyLeading: false,
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Center(
            child: Text(
              '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
              style: const TextStyle(color: _ink, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _ink,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${widget.certification.questions.length} questions • ${widget.certification.durationMinutes} minutes',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: seconds / (widget.certification.durationMinutes * 60),
                  minHeight: 8,
                  backgroundColor: Colors.white24,
                  color: const Color(0xff8bd2d8),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Réponds aux questions avant la fin du temps.',
          style: const TextStyle(color: _muted, fontSize: 14),
        ),
        ...widget.certification.questions.asMap().entries.map((entry) {
          final i = entry.key;
          final q = entry.value;
          final selected = answers[q.id] ?? <String>{};
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Color(0xffdce4f1)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${i + 1}. ${q.text}',
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (q.type == 'multiple_choice')
                    ...q.options.map(
                      (option) => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(option),
                        value: selected.contains(option),
                        onChanged: (v) => setState(() {
                          final next = {...selected};
                          v == true ? next.add(option) : next.remove(option);
                          answers[q.id] = next;
                        }),
                      ),
                    )
                  else
                    RadioGroup<String>(
                      groupValue: selected.firstOrNull,
                      onChanged: (v) => setState(() => answers[q.id] = {v!}),
                      child: Column(
                        children: q.options
                            .map(
                              (option) => RadioListTile<String>(
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                title: Text(option),
                                value: option,
                              ),
                            )
                            .toList(),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: submitting ? null : _submit,
          style: FilledButton.styleFrom(
            backgroundColor: _teal,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text('Soumettre mes réponses'),
        ),
      ],
    ),
  );

  Future<void> _submit() async {
    if (submitting || !mounted) return;
    submitting = true;
    timer?.cancel();
    try {
      final result = await context.read<CertificationsProvider>().submit(
        widget.certification,
        answers,
        userId: widget.userId,
        candidateName: widget.candidateName,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (d) => AlertDialog(
          title: Text(
            result.passed ? 'Certification réussie !' : 'Quiz terminé',
          ),
          content: Text(
            'Votre score : ${result.score}%\n${result.passed ? 'Votre certificat est disponible dans Mes certificats.' : 'Le seuil requis est ${widget.certification.passingScore}%.'}',
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(d);
                Navigator.pop(context);
                if (result.passed) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MyCertificatesScreen(),
                    ),
                  );
                }
              },
              child: const Text('Terminer'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Soumission impossible : $e')));
      }
      if (mounted) Navigator.pop(context);
    }
  }
}
