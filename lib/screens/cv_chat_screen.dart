import '../app_theme.dart';
import '../widgets/lagune.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/cv_simulator.dart';
import 'cv_preview_screen.dart';

class _Msg {
  String text;
  final bool bot;
  Cv? cv;
  bool played = false;
  _Msg(this.text, {required this.bot});
}

class CvChatScreen extends StatefulWidget {
  const CvChatScreen({super.key});

  @override
  State<CvChatScreen> createState() => _CvChatScreenState();
}

class _CvChatScreenState extends State<CvChatScreen> {
  final List<_Msg> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  Cv _cv = Cv();
  bool _started = false;
  bool _thinking = false;
  bool _busy = false;
  int _gen = 0;

  @override
  void initState() {
    super.initState();
    _welcome();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _welcome() {
    _botSays(
    "Bonjour. Présentez-vous librement en un seul message : nom, études, "
        "stages, compétences, projets, objectif. Je vous poserai ensuite "
        "quelques questions pour enrichir votre CV.",
  );
  }

  void _jumpToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  Future<void> _botSays(String text, {Cv? cv}) async {
    final gen = _gen;
    setState(() {
      _busy = true;
      _thinking = true;
    });
    _jumpToEnd();

    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted || gen != _gen) return;

    final msg = _Msg('', bot: true);
    setState(() {
      _thinking = false;
      _messages.add(msg);
    });

    for (var i = 0; i < text.length; i += 3) {
      await Future.delayed(const Duration(milliseconds: 14));
      if (!mounted || gen != _gen) return;
      setState(() => msg.text = text.substring(0, math.min(i + 3, text.length)));
      _jumpToEnd();
    }

    if (cv != null) {
      setState(() => msg.cv = cv);
      _jumpToEnd();
    }
    setState(() => _busy = false);
  }

  String _reply(Update up) {
    final b = StringBuffer();
    if (up.understood.isNotEmpty) {
      b.write("J'ai noté : ${up.understood.join(' ; ')}. ");
    }
    if (up.actions.isNotEmpty) {
      b.write('Modification : ${up.actions.join(' ; ')}. ');
    }
    b.write(up.question ??
        'Vous pouvez générer le PDF ou ajouter d’autres informations.');
    return b.toString().trim();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _busy) return;

    setState(() {
      _messages.add(_Msg(text, bot: false));
      _controller.clear();
    });
    _jumpToEnd();

    final up = processMessage(_cv, text);

    if (!up.changed) {
      await _botSays(
        "Je n'ai pas compris. Essayez par exemple : « j'ai fait un stage "
            "chez Orange » ou « je maîtrise Python et SQL ».",
      );
      return;
    }

    _started = true;
    await _botSays(_reply(up), cv: _cv.copy());
  }

  void _restart() {
    _gen++;
    setState(() {
      _messages.clear();
      _controller.clear();
      _cv = Cv();
      _started = false;
      _busy = false;
      _thinking = false;
    });
    _welcome();
  }

  void _openPdf(Cv cv) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CvPreviewScreen(cv: cv)),
    );
  }

  Widget _bubble(_Msg m) {
    if (m.text.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: m.bot ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        decoration: BoxDecoration(
          color: m.bot ? Colors.white : scheme.primary,
          border: m.bot ? Border.all(color: Lagune.line) : null,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(m.bot ? 4 : 20),
            topRight: Radius.circular(m.bot ? 20 : 4),
            bottomLeft: const Radius.circular(20),
            bottomRight: const Radius.circular(20),
          ),
        ),
        child: Text(
          m.text,
          style: TextStyle(
            height: 1.5,
            color: m.bot ? scheme.onSurface : scheme.onPrimary,
          ),
        ),
      ),
    );
  }

  Widget _thinkingRow() =>const Padding(
    padding: EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        SizedBox(width: 8),
        Text('Analyse...'),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PageBar(
        'Assistant CV',
        back: false,
        action: RoundAction(Icons.refresh_rounded, 'Recommencer', _restart),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_thinking ? 1 : 0),
              itemBuilder: (context, i) {
                if (i >= _messages.length) return _thinkingRow();
                final m = _messages[i];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (i == 0)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Icon(
                              Icons.auto_awesome_outlined,
                              size: 18,
                              color: Lagune.primary,
                            ),
                            SizedBox(width: 7),
                            Text('STAGECONNECT PREMIUM', style: Lagune.eyebrow),
                          ],
                        ),
                      ),
                    _bubble(m),
                    if (m.cv != null)
                      _CvCard(
                        cv: m.cv!,
                        animate: !m.played,
                        onDone: () => m.played = true,
                        onGrow: _jumpToEnd,
                        onPdf: () => _openPdf(m.cv!),
                      ),
                  ],
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      enabled: !_busy,
                      minLines: 1,
                      maxLines: 5,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: _started
                            ? 'Répondez ou ajoutez des informations...'
                            : 'Présentez-vous...',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _busy ? null : _send,
                    tooltip: 'Envoyer',
                    icon: const Icon(Icons.arrow_upward_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Le CV apparaît section par section, comme s'il était rédigé en direct.
class _CvCard extends StatefulWidget {
  final Cv cv;
  final bool animate;
  final VoidCallback onDone;
  final VoidCallback onGrow;
  final VoidCallback onPdf;

  const _CvCard({
    required this.cv,
    required this.animate,
    required this.onDone,
    required this.onGrow,
    required this.onPdf,
  });

  @override
  State<_CvCard> createState() => _CvCardState();
}

class _CvCardState extends State<_CvCard> {
  late List<Widget Function()> _sections;
  late int _shown;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _sections = _buildSections();
    _shown = widget.animate ? 1 : _sections.length;

    if (!widget.animate) return;
    _timer = Timer.periodic(const Duration(milliseconds: 350), (t) {
      if (!mounted) return;
      if (_shown < _sections.length) {
        setState(() => _shown++);
        widget.onGrow();
      } else {
        t.cancel();
        widget.onDone();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _block(String title, List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 4),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
      ...children,
    ],
  );

  List<Widget Function()> _buildSections() {
    final cv = widget.cv;
    Widget list(String title, List<String> items) =>
        _block(title, [Text(items.join(', '))]);

    return [
          () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(cv.displayName,
              style: Theme.of(context).textTheme.headlineSmall),
          if (cv.title.isNotEmpty)
            Text(cv.title,
                style: Lagune.item.copyWith(color: Lagune.primary)),
          if (cv.contactLine.isNotEmpty) Text(cv.contactLine),
        ],
      ),
      if (cv.summaryText.isNotEmpty)
            () => _block('PROFIL', [Text(cv.summaryText)]),
      if (cv.experiences.isNotEmpty)
            () => _block('EXPÉRIENCE', [
          for (final e in cv.experiences) ...[
            Text('${e.role} - ${e.company}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            if (e.period.isNotEmpty) Text(e.period, style: Lagune.caption),
            for (final m in e.missions) Text('• $m'),
          ],
        ]),
      if (cv.educations.isNotEmpty)
            () => _block('FORMATION', [
          for (final e in cv.educations)
            Text([e.degree, e.school, e.detail]
                .where((x) => x.isNotEmpty)
                .join(' - ')),
        ]),
      if (cv.showProjects && cv.projects.isNotEmpty)
            () => _block('PROJETS', [for (final p in cv.projects) Text('• $p')]),
      if (cv.skills.isNotEmpty)
            () => _block('COMPÉTENCES', [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final s in cv.skills) BadgeLabel(s)],
          ),
        ]),
      if (cv.qualities.isNotEmpty) () => list('QUALITÉS', cv.qualities),
      if (cv.languages.isNotEmpty) () => list('LANGUES', cv.languages),
      if (cv.certifications.isNotEmpty)
            () => list('CERTIFICATIONS', cv.certifications),
      if (cv.activities.isNotEmpty)
            () => list('VIE ASSOCIATIVE', cv.activities),
      if (cv.interests.isNotEmpty)
            () => list('CENTRES D’INTÉRÊT', cv.interests),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 300),
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final section in _sections.take(_shown)) section(),
              if (_shown >= _sections.length) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: widget.onPdf,
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Générer le PDF'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}