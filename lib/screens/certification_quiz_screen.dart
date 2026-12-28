import 'dart:async';

import '../app_theme.dart';
import '../widgets/lagune.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/certification.dart';
import '../providers/certifications_provider.dart';
import 'my_certificates_screen.dart';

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
    appBar: PageBar(
      'Quiz',
      back: false,
      action: BadgeLabel(
        '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
        icon: Icons.timer_outlined,
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      children: [
        Text(widget.certification.title.toUpperCase(), style: Lagune.eyebrow),
        const SizedBox(height: 5),
        Text(
          '${widget.certification.questions.length} questions · ${widget.certification.durationMinutes} minutes',
          style: Lagune.title,
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          value: seconds / (widget.certification.durationMinutes * 60),
          minHeight: 7,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 10),
        Text(
          'Réponds aux questions avant la fin du temps.',
          style: Lagune.caption,
        ),
        ...widget.certification.questions.asMap().entries.map((entry) {
          final i = entry.key;
          final q = entry.value;
          final selected = answers[q.id] ?? <String>{};
          final multi = q.type == 'multiple_choice';
          Widget choice(String option, Widget tile) {
            final checked = selected.contains(option);
            final letter = String.fromCharCode(65 + q.options.indexOf(option));
            return Container(
              margin: const EdgeInsets.only(top: 9),
              decoration: Lagune.panel(
                radius: 14,
                color: checked ? Lagune.mint : Colors.white,
                border: checked ? Lagune.primary : Lagune.line,
              ),
              child: Material(
                type: MaterialType.transparency,
                child: ListTileTheme(
                  contentPadding: const EdgeInsets.only(left: 13, right: 8),
                  minLeadingWidth: 30,
                  horizontalTitleGap: 10,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      tile,
                      Positioned(
                        left: 12,
                        child: IgnorePointer(
                          child: Container(
                            alignment: Alignment.center,
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: checked
                                  ? Lagune.primary
                                  : Lagune.background,
                            ),
                            child: Text(
                              letter,
                              style: Lagune.button.copyWith(
                                color: checked ? Colors.white : Lagune.muted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 25),
              Text(
                'Question ${i + 1} / ${widget.certification.questions.length}',
                style: Lagune.eyebrow,
              ),
              const SizedBox(height: 7),
              Text(q.text, style: Lagune.title),
              const SizedBox(height: 6),
              Text(
                multi ? 'Plusieurs réponses possibles' : 'Une seule réponse',
                style: Lagune.caption,
              ),
              const SizedBox(height: 6),
              if (multi)
                ...q.options.map(
                  (option) => choice(
                    option,
                    CheckboxListTile(
                      contentPadding: const EdgeInsets.only(left: 54, right: 9),
                      title: Text(option, style: Lagune.button),
                      value: selected.contains(option),
                      onChanged: (v) => setState(() {
                        final next = {...selected};
                        v == true ? next.add(option) : next.remove(option);
                        answers[q.id] = next;
                      }),
                    ),
                  ),
                )
              else
                RadioGroup<String>(
                  groupValue: selected.firstOrNull,
                  onChanged: (v) => setState(() => answers[q.id] = {v!}),
                  child: Column(
                    children: q.options
                        .map(
                          (option) => choice(
                            option,
                            RadioListTile<String>(
                              controlAffinity: ListTileControlAffinity.trailing,
                              contentPadding: const EdgeInsets.only(
                                left: 54,
                                right: 9,
                              ),
                              title: Text(option, style: Lagune.button),
                              value: option,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
            ],
          );
        }),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: submitting ? null : _submit,
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.arrow_forward_rounded, size: 17),
          label: const Text('Soumettre mes réponses'),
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
          scrollable: true,
          icon: Center(
            child: SizedBox.square(
              dimension: 112,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CircularProgressIndicator(
                      strokeWidth: 8,
                      backgroundColor: Lagune.line,
                      color: Lagune.primary,
                      value: result.score / 100,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        result.passed
                            ? Icons.emoji_events_outlined
                            : Icons.track_changes_rounded,
                        color: Lagune.primary,
                        size: 28,
                      ),
                      Text('${result.score} %', style: Lagune.title),
                    ],
                  ),
                ],
              ),
            ),
          ),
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
