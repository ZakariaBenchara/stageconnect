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

  static const _suggestions = ['Résumé plus court', 'Sans projets', 'Avec projets'];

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
      "Bonjour. Parlez-moi de vous comme à un recruteur : votre nom, vos "
          "études, vos stages, vos compétences, vos projets. Exemple : « Je "
          "m'appelle Aymen Alaoui, je suis étudiant ingénieur en 4e année à "
          "l'ENIAD. J'ai fait un stage chez Orange pendant 2 mois. Je maîtrise "
          "Flutter, Dart et Git. Je cherche un PFE de 6 mois en développement "
          "mobile. »",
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
      b.write("J'ai compris : ${up.understood.join(' ; ')}. ");
    }
    if (up.actions.isNotEmpty) {
      b.write('Modification : ${up.actions.join(' ; ')}. ');
    }
    if (up.missing.isEmpty) {
      b.write('Votre CV est complet, vous pouvez générer le PDF.');
    } else {
      b.write('Il me manque encore : ${up.missing.join(', ')}. ');
      if (up.hint != null) b.write('Par exemple : « ${up.hint} »');
    }
    return b.toString().trim();
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty || _busy) return;

    setState(() {
      _messages.add(_Msg(text, bot: false));
      _controller.clear();
    });
    _jumpToEnd();

    final up = processMessage(_cv, text);

    if (!up.changed) {
      await _botSays(
        _started
            ? "Je n'ai pas compris cette information. Essayez par exemple : "
            "« J'ai fait un stage chez Orange », « Mes compétences : "
            "Python, SQL » ou « résumé plus court »."
            : "Je n'ai trouvé aucune information exploitable. Dites-moi par "
            "exemple : « Je m'appelle Prénom Nom, je suis étudiant "
            "ingénieur à l'ENIAD ».",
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
          color: m.bot ? scheme.surfaceContainerHighest : scheme.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          m.text,
          style: TextStyle(color: m.bot ? scheme.onSurface : scheme.onPrimary),
        ),
      ),
    );
  }

  Widget _thinkingRow() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        const SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 8),
        Text('Analyse...',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assistant CV'),
        actions: [
          IconButton(
            tooltip: 'Recommencer',
            onPressed: _restart,
            icon: const Icon(Icons.refresh),
          ),
        ],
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
          if (_started && !_busy)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final s in _suggestions)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(s),
                        onPressed: () => _send(s),
                      ),
                    ),
                ],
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
                            ? 'Ajoutez ou modifiez des informations...'
                            : 'Présentez-vous...',
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _busy ? null : () => _send(),
                    icon: const Icon(Icons.send),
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
  late List<String> _keys;
  late int _shown;
  Timer? _timer;

  static List<String> _sectionKeys(Cv cv) => [
    'header',
    if (cv.summaryText.isNotEmpty) 'profil',
    if (cv.experiences.isNotEmpty) 'exp',
    if (cv.educations.isNotEmpty) 'edu',
    if (cv.skills.isNotEmpty) 'skills',
    if (cv.showProjects && cv.projects.isNotEmpty) 'projects',
    if (cv.languages.isNotEmpty) 'langs',
  ];

  @override
  void initState() {
    super.initState();
    _keys = _sectionKeys(widget.cv);
    if (!widget.animate) {
      _shown = _keys.length;
      return;
    }
    _shown = 1;
    if (_shown >= _keys.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onDone());
      return;
    }
    _timer = Timer.periodic(const Duration(milliseconds: 450), (t) {
      if (!mounted) return;
      setState(() => _shown++);
      widget.onGrow();
      if (_shown >= _keys.length) {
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

  Widget _title(String t) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 4),
    child: Text(t,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
          color: Theme.of(context).colorScheme.primary,
        )),
  );

  Widget _line(String left, String right) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(left,
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        if (right.isNotEmpty)
          Text(right,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ],
    ),
  );

  Widget _section(String key) {
    final cv = widget.cv;
    switch (key) {
      case 'header':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(cv.displayName,
                style: Theme.of(context).textTheme.headlineSmall),
            if (cv.title.isNotEmpty)
              Text(cv.title, style: Theme.of(context).textTheme.titleMedium),
            if (cv.objective.isNotEmpty) Text(cv.objective),
            if (cv.contactLine.isNotEmpty) Text(cv.contactLine),
          ],
        );
      case 'profil':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [_title('PROFIL'), Text(cv.summaryText)],
        );
      case 'exp':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _title('EXPÉRIENCE'),
            for (final e in cv.experiences)
              _line('${e.role} - ${e.company}', e.period),
          ],
        );
      case 'edu':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _title('FORMATION'),
            for (final e in cv.educations)
              _line(
                [e.degree, e.school].where((x) => x.isNotEmpty).join(' - '),
                e.detail,
              ),
          ],
        );
      case 'skills':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _title('COMPÉTENCES'),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final s in cv.skills) Chip(label: Text(s))],
            ),
          ],
        );
      case 'projects':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _title('PROJETS'),
            for (final p in cv.projects) Text('• $p'),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [_title('LANGUES'), Text(cv.languages.join('  |  '))],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = _shown >= _keys.length;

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
              for (var i = 0; i < _shown && i < _keys.length; i++)
                _section(_keys[i]),
              if (done) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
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