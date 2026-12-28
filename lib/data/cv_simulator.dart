class Experience {
  final String role, company, period;
  final List<String> missions = [];
  Experience({required this.role, required this.company, this.period = ''});
}

class Education {
  final String degree, school, detail;
  const Education({required this.degree, this.school = '', this.detail = ''});
}

class Cv {
  String name = '', title = '', objective = '', email = '', phone = '', city = '';
  bool shortSummary = false;
  bool showProjects = true;
  final List<Experience> experiences = [];
  final List<Education> educations = [];
  final List<String> skills = [], projects = [], languages = [];

  String link = '', motivation = '';
  String pending = ''; // question en attente
  final Set<String> asked = {};
  final List<String> qualities = [], certifications = [], activities = [], interests = [];

  String get displayName => name.isEmpty ? '[Votre nom]' : name;
  String get contactLine =>
      [email, phone, city, link].where((e) => e.isNotEmpty).join('  |  ');

  /// Profil court : qui je suis, ce que je cherche, pourquoi.
  /// Il ne répète pas les autres rubriques.
  String get summaryText {
    var intro = title;
    if (intro.isNotEmpty && educations.isNotEmpty) {
      final e = educations.first;
      if (e.detail.isNotEmpty) intro += ' en ${e.detail}';
      if (e.school.isNotEmpty) intro += ' à ${e.school}';
    }
    final parts = [intro, objective, if (!shortSummary) motivation];
    return parts.where((p) => p.isNotEmpty).map((p) => '$p.').join(' ');
  }

  Cv copy() {
    final c = Cv()
      ..name = name
      ..title = title
      ..objective = objective
      ..email = email
      ..phone = phone
      ..link = link
      ..motivation = motivation
      ..city = city
      ..shortSummary = shortSummary
      ..showProjects = showProjects;
    c.qualities.addAll(qualities);
    c.certifications.addAll(certifications);
    c.activities.addAll(activities);
    c.interests.addAll(interests);
    c.experiences.addAll(experiences);
    c.educations.addAll(educations);
    c.skills.addAll(skills);
    c.projects.addAll(projects);
    c.languages.addAll(languages);
    return c;
  }
}

class Update {
  final List<String> understood = [], actions = [];
  List<String> missing = [];
  String? hint;
  String? question;
  bool get changed => understood.isNotEmpty || actions.isNotEmpty;
}

// ---------- Outils ----------

const _from = 'àâäéèêëîïôöùûüç’';
const _to = "aaaeeeeiioouuuc'";

/// Minuscules sans accents, de même longueur que l'original.
String _norm(String s) => s.split('').map((c) {
  final low = c.toLowerCase();
  final x = low.length == 1 ? low : c;
  final i = _from.indexOf(x);
  return i < 0 ? x : _to[i];
}).join();

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

const _vocab = [
  'appelle', 'étudiant', 'ingénieur', 'compétences', 'maîtrise', 'développé',
  'développement', 'entreprise', 'société', 'recherche', 'cherche', 'travaillé',
  'anglais', 'français', 'université', 'licence', 'application', 'connais',
];

/// Vrai si les deux mots diffèrent d'une seule faute de frappe.
bool _oneTypo(String a, String b) {
  if (a == b || (a.length - b.length).abs() > 1) return false;
  var i = 0;
  while (i < a.length && i < b.length && a[i] == b[i]) {
    i++;
  }
  if (a.length > b.length) return a.substring(i + 1) == b.substring(i);
  if (a.length < b.length) return a.substring(i) == b.substring(i + 1);
  if (a.substring(i + 1) == b.substring(i + 1)) return true;
  return i + 1 < a.length &&
      a[i] == b[i + 1] &&
      a[i + 1] == b[i] &&
      a.substring(i + 2) == b.substring(i + 2);
}

String _fixTypos(String text) =>
    text.replaceAllMapped(RegExp(r'[A-Za-zÀ-ÿ]{6,}'), (m) {
      final w = _norm(m[0]!);
      for (final v in _vocab) {
        final n = _norm(v);
        if (w != '${n}s' && w != '${n}e' && '${w}s' != n && _oneTypo(w, n)) return v;
      }
      return m[0]!;
    });

const _tech = {
  'flutter': 'Flutter', 'dart': 'Dart', 'python': 'Python', 'java': 'Java',
  'javascript': 'JavaScript', 'typescript': 'TypeScript', 'react': 'React',
  'node.js': 'Node.js', 'nodejs': 'Node.js', 'php': 'PHP', 'laravel': 'Laravel',
  'sql': 'SQL', 'mysql': 'MySQL', 'mongodb': 'MongoDB', 'git': 'Git',
  'github': 'GitHub', 'docker': 'Docker', 'linux': 'Linux', 'html': 'HTML',
  'css': 'CSS', 'c++': 'C++', 'c#': 'C#', 'kotlin': 'Kotlin', 'swift': 'Swift',
  'firebase': 'Firebase', 'figma': 'Figma', 'excel': 'Excel',
  'django': 'Django', 'angular': 'Angular', 'tensorflow': 'TensorFlow',
};

/// Début d'une idée : permet de comprendre un texte sans ponctuation.
final _markers = <String, RegExp>{
  'name': RegExp(r"\b(je m'? ?ap+el+e|mon nom est|moi c'est|my name is|nom ?:)"),
  'study': RegExp(r"\b(je suis|j'etudie|je fais mes etudes|etudiante? )"),
  'exp': RegExp(r"\b(j'ai (fait|effectue|passe|eu) (un |mon )?(stage|alternance)|j'ai travaille|j'ai bosse|stage (chez|a) )"),
  'goal': RegExp(r"\b(je (re)?cherche|je veux|je souhaite|j'aimerais|a la recherche d)"),
  'skills': RegExp(r"\b((mes )?competences?|je maitrise|je connais|je sais|j'utilise|skills)\b"),
  'project': RegExp(r"\b(j'ai (aussi )?(developpe|cree|realise|concu|code)|(mon |un )?projets? ?:|mon projet)"),
  'lang': RegExp(r"\b(je parle|(mes )?langues?)\b"),
  'quality': RegExp(r"\b((mes )?qualites|soft skills)\b"),
  'cert': RegExp(r"\b((j'ai )?(une |des )?(mes )?certifications?|certifie)\b"),
  'activity': RegExp(r"\b((je suis )?membre|benevole|(mes )?activites)\b"),
  'interest': RegExp(r"\b(j'aime\b|(mes )?loisirs|(mes )?centres? d'interets?|passionnee? (de|par))"),
  'home': RegExp(r"\b(j'habite|je vis|je reside)\b"),
};

const _stop = r"(?=\s+(?:pendant|durant|pour|en|de|depuis|ou|et|je|j'|comme|a)\b|\s+\d|[,.;!?\n]|$)";

/// Cherche dans le texte normalisé, mais renvoie le texte d'origine.
String? _grab(String s, String pattern) {
  final m = RegExp(pattern).firstMatch(_norm(s));
  if (m == null) return null;
  final head = m[0]!.length - m[1]!.length;
  final v = s.substring(m.start + head, m.end).trim();
  return v.isEmpty ? null : v;
}

List<(String, String)> _segments(String text) {
  final out = <(String, String)>[];
  for (final sentence in text.split(RegExp(r'(?<=[.!?;])\s+|\n+'))) {
    final n = _norm(sentence);
    final cuts = <(int, String)>[
      for (final e in _markers.entries)
        for (final m in e.value.allMatches(n)) (m.start, e.key),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    for (var i = 0; i < cuts.length; i++) {
      // « je suis à la recherche » est un objectif, pas des études.
      final end = i + 1 < cuts.length ? cuts[i + 1].$1 : sentence.length;
      final part = sentence.substring(cuts[i].$1, end).trim();
      out.add((cuts[i].$2, part.replaceAll(RegExp(r'([,.;!?]|\s+et( aussi)?)+$'), '')));
    }
  }
  return out;
}

// ---------- Analyse ----------

const _questions = {
  'name': 'Quel est votre nom complet ?',
  'email': 'Quelle est votre adresse e-mail ?',
  'education': 'Dans quel établissement étudiez-vous ?',
  'skills': 'Quelles sont vos compétences techniques ?',
  'experience': 'Avez-vous fait un stage ? Dans quelle entreprise ? (ou « non »)',
  'mission': 'Pendant ce stage, qu’avez-vous réalisé concrètement ?',
  'project': 'Décrivez un projet : que fait-il et avec quels outils ?',
  'languages': 'Quelles langues parlez-vous, et à quel niveau ?',
  'quality': 'Quelles sont vos principales qualités ?',
  'motivation': 'Qu’est-ce qui vous motive pour ce stage ?',
};

bool _isEmpty(Cv cv, String id) => switch (id) {
  'name' => cv.name.isEmpty,
  'email' => cv.email.isEmpty,
  'education' => cv.educations.isEmpty,
  'skills' => cv.skills.isEmpty,
  'experience' => cv.experiences.isEmpty,
  'mission' => cv.experiences.isNotEmpty && cv.experiences.last.missions.isEmpty,
  'project' => cv.projects.isEmpty,
  'languages' => cv.languages.isEmpty,
  'quality' => cv.qualities.isEmpty,
  _ => cv.motivation.isEmpty,
};

/// Range une réponse courte (sans mot-clé) dans la rubrique demandée.
bool _answer(Cv cv, String id, String text) {
  final t = _cap(text.replaceAll(RegExp(r'[.!]+$'), ''));
  List<String> items() => t.split(RegExp(r'\s*(?:,|;|\bet\b)\s*')).map(_cap).toList();
  switch (id) {
    case 'name' when t.split(' ').length <= 4:
      cv.name = t.split(' ').map(_cap).join(' ');
    case 'education':
      cv.educations.add(Education(degree: 'Formation', school: t));
    case 'skills':
      cv.skills.addAll(items());
    case 'experience' when t.split(' ').length <= 4:
      cv.experiences.add(Experience(role: 'Stage', company: t));
    case 'mission' when cv.experiences.isNotEmpty:
      cv.experiences.last.missions.add(t);
    case 'project':
      cv.projects.add(t);
    case 'languages':
      cv.languages.addAll(items());
    case 'quality':
      cv.qualities.addAll(items());
    case 'motivation':
      cv.motivation = t;
    default:
      return false;
  }
  return true;
}

void _nextQuestion(Cv cv, Update up) {
  cv.pending = '';
  for (final q in _questions.entries) {
    if (_isEmpty(cv, q.key) && cv.asked.add(q.key)) {
      cv.pending = q.key;
      up.question = q.value;
      return;
    }
  }
}

Update processMessage(Cv cv, String raw) {
  final asked = cv.pending;
  final text = raw.trim();
  final skip = RegExp(r'^(non|passer|rien|aucun|aucune)\b').hasMatch(_norm(text));
  final command = RegExp(r'\b(retire|enleve|supprime|plus court|plus long|sans projet|avec projet)')
      .hasMatch(_norm(text));
  var up = Update();
  if (asked.isNotEmpty && skip) {
    up.actions.add('question passée');
  } else if (!command &&
      (asked == 'mission' || asked == 'motivation' || asked == 'project') &&
      _answer(cv, asked, text)) {
    up.understood.add('réponse ajoutée');
  } else {
    up = _parse(cv, text);
    if (!up.changed && asked.isNotEmpty && _answer(cv, asked, text)) {
      up.understood.add('réponse ajoutée');
    }
  }
  if (up.changed) _nextQuestion(cv, up);
  return up;
}

/// « supprime les langues », « enlève la rubrique loisirs »...
Update? _removeSection(Cv cv, String raw) {
  final m = RegExp(
      r"\b(?:supprime[rz]?|enleve[rz]?|retire[rz]?|efface[rz]?) (?:(?:la|les|le|mes|ma|mon|toutes?|rubrique|section|partie) |l')*(competences|langues|qualites|certifications?|activites|vie associative|loisirs|centres? d'interets?|formations?|experiences?|stages?|projets?|motivation|objectif)\b")
      .firstMatch(_norm(raw.replaceAll('’', "'")));
  if (m == null) return null;
  final word = m[1]!;
  final sections = <String, (String, void Function())>{
    'compet': ('skills', cv.skills.clear),
    'langue': ('languages', cv.languages.clear),
    'qualit': ('quality', cv.qualities.clear),
    'certif': ('certs', cv.certifications.clear),
    'activi': ('activities', cv.activities.clear),
    'vie as': ('activities', cv.activities.clear),
    'loisir': ('interests', cv.interests.clear),
    'centre': ('interests', cv.interests.clear),
    'format': ('education', cv.educations.clear),
    'experi': ('experience', cv.experiences.clear),
    'stage': ('experience', cv.experiences.clear),
    'projet': ('project', cv.projects.clear),
    'motiva': ('motivation', () => cv.motivation = ''),
    'object': ('objective', () => cv.objective = ''),
  };
  final found = sections.entries.firstWhere((e) => word.startsWith(e.key)).value;
  found.$2();
  cv.asked.add(found.$1); // ne pas reposer la question
  return Update()..actions.add('rubrique « $word » supprimée');
}

Update _parse(Cv cv, String raw) {
  final removed = _removeSection(cv, raw);
  if (removed != null) return removed;

  final up = Update();
  final text = _fixTypos(raw.trim().replaceAll('’', "'"));
  final lower = _norm(text);

  void setValue(String label, String? v, String old, void Function(String) save) {
    if (v == null || v == old) return;
    save(v);
    up.understood.add('$label : $v');
  }

  bool addTo(List<String> list, String v) {
    if (v.isEmpty || list.any((e) => _norm(e) == _norm(v))) return false;
    list.add(v);
    return true;
  }

  setValue('e-mail', RegExp(r'[\w.+\-]+@[\w\-]+(\.[\w\-]+)+').firstMatch(text)?[0],
      cv.email, (v) => cv.email = v);
  setValue('téléphone', RegExp(r'(\+212|\b0)[ .\-]?[5-7]([ .\-]?\d){8}').firstMatch(text)?[0],
      cv.phone, (v) => cv.phone = v);

  setValue('lien', RegExp(r'(github|linkedin)\.com/[\w\-/]+').firstMatch(text)?[0],
      cv.link, (v) => cv.link = v);

  // Listes libres : « mes qualités sont ... », « j'aime ... ».
  void addItems(List<String> list, String label, String? found) {
    var added = false;
    for (final x in (found ?? '').replaceAll(RegExp(r'\s*(github|linkedin)\.com\S*'), '').split(RegExp(r'\s*(?:,|\bet\b)\s*'))) {
      if (x.length > 2 && addTo(list, _cap(x))) added = true;
    }
    if (added) up.understood.add(label);
  }

  var lastKind = '', lastPart = '';

  final skillsBefore = cv.skills.length;
  final projectsBefore = cv.projects.length;
  final langsBefore = cv.languages.length;
  final isRemoval = RegExp(r'\b(retire|enleve|supprime)').hasMatch(lower);

  for (final (kind, s) in _segments(text)) {
    final n = _norm(s);
    // « stage chez X où j'ai ... » : c'est une mission de ce stage.
    final isMission = kind == 'project' &&
        lastKind == 'exp' &&
        RegExp(r'\bou$').hasMatch(_norm(lastPart));
    lastKind = kind;
    lastPart = s;
    if (isMission && cv.experiences.isNotEmpty) {
      final m = s.replaceFirst(RegExp(r"^j'ai (aussi )?", caseSensitive: false), '');
      if (addTo(cv.experiences.last.missions, _cap(m))) up.understood.add('mission');
      continue;
    }
    switch (kind) {
      case 'quality':
        addItems(cv.qualities, 'qualités',
            _grab(s, r"(?:qualites|soft skills)\s*(?::|sont)?\s*(.+)"));
      case 'cert':
        addItems(cv.certifications, 'certification',
            _grab(s, r"(?:certifications?|certifie)\s*(?::|en |est |sont )?\s*(.+)"));
      case 'activity':
        final a = s.replaceFirst(RegExp(r'^(je suis |mes activités ?:? ?)', caseSensitive: false), '');
        if (a.length > 8 && addTo(cv.activities, _cap(a))) up.understood.add('activité');
      case 'interest':
        addItems(cv.interests, 'loisirs', _grab(s,
            r"(?:j'aime|loisirs|interets?|passionnee? (?:de|par))\s*(?::|sont)?\s*(.+)"));
      case 'name':
        final v = _grab(s,
            r"(?:ap+el+e|nom est|moi c'est|name is|nom ?:)\s+((?:(?!(?:et|je|j'|etudiant)\b)[a-z\-]+ ?){1,3})");
        setValue('nom', v?.split(' ').map(_cap).join(' '), cv.name, (x) => cv.name = x);
      case 'study':
        final title = _grab(s,
            r"((?:eleve[- ]?ingenieur|etudiante?|ingenieur|developpeu(?:r|se)|technicien(?:ne)?|laureate?)(?: (?:ingenieur|en (?!\d)[a-z]+(?: [a-z]+)?(?= a\b| au\b|,|$)))?)");
        if (title != null) {
          final nice = _cap(title).replaceAll('ingenieur', 'ingénieur').replaceAll('Etudiant', 'Étudiant');
          setValue('statut', nice, cv.title, (x) => cv.title = x);
        }
        var school = _grab(s,
            r"\b(eniad|ensias|ensa[a-z]*|emsi|emi|fst|fsdm|inpt|um6p|ofppt|est)\b(?! (?:un|une|en)\b)")?.toUpperCase();
        school ??= _grab(s, r"(?:\ba l'|\ba la |\bau |\ba )((?:universite|ecole|faculte|institut|lycee)[a-z '\-]*?)" + _stop);
        final year = RegExp(r'(\d)\s*(?:e|eme|ere|er)?\s*annee').firstMatch(n)?[1];
        if (school != null || year != null) {
          final degree = n.contains('licence')
              ? 'Licence'
              : n.contains('master')
              ? 'Master'
              : n.contains('ingenieur')
              ? 'Cycle ingénieur'
              : 'Formation';
          if (!cv.educations.any((e) => e.school == (school ?? ''))) {
            cv.educations.add(Education(
                degree: degree,
                school: school ?? '',
                detail: year == null ? '' : '${year}e année'));
            up.understood.add('formation');
          }
        }
      case 'exp':
        final company = _grab(s,
            r"(?:\bchez |\bsociete |\bentreprise |\bau sein de |\bstage a )([a-z0-9&\-]+(?: [a-z0-9&\-]+){0,2}?)" + _stop);
        if (company == null) break;
        final name = _cap(company);
        final d = RegExp(r'(\d+)\s*(mois|semaines?)').firstMatch(n);
        final domain = _grab(s,
            r"(?:stage|alternance)(?: de \d+ \w+)? (?:en |de )((?!\d)[a-z ]+?)(?= chez| a | au | pendant|,|$)");
        if (!cv.experiences.any((e) => _norm(e.company) == _norm(name))) {
          final base = n.contains('alternance') ? 'Alternance' : n.contains('stage') ? 'Stage' : 'Poste';
          cv.experiences.add(Experience(
              role: domain == null ? base : '$base en $domain',
              company: name,
              period: d == null ? '' : '${d[1]} ${d[2]}'));
          up.understood.add('expérience chez $name');
        }
      case 'goal':
        final wanted = _grab(s,
            r"(?:cherche|veux|souhaite|aimerais|recherche d(?:e |'))\s*(?:(?:faire|trouver|effectuer) )?(.+)");
        if (wanted != null) {
          setValue('objectif', 'Recherche $wanted', cv.objective, (x) => cv.objective = x);
        }
      case 'skills':
        final list = _grab(s,
            r"(?:competences?(?: techniques?)?|maitrise|connais|sais|utilise|skills)\s*(?::|sont|est)?\s*(.+)");
        for (var item in (list ?? '').split(RegExp(r'\s*(?:,|/|\bet\b)\s*'))) {
          item = item.replaceFirst(RegExp(r"^(?:(?:bien|aussi|utiliser|coder|programmer|en|le|la|les|du|de)\s+|l')+", caseSensitive: false), '').trim();
          final words = item.split(' ');
          // « flutter dart » sans virgule : deux technologies.
          final parts = words.every((w) => _tech.containsKey(_norm(w))) ? words : [item];
          for (final p in parts) {
            if (p.isNotEmpty && p.split(' ').length <= 3 && !isRemoval) {
              addTo(cv.skills, _tech[_norm(p)] ?? _cap(p));
            }
          }
        }
      case 'project':
        var p = _grab(s, r"(?:developpe|cree|realise|concu|code|projets? ?:?)\s*:?\s*(.+)");
        p = p?.replaceFirst(RegExp(r'^(est|:)\s+'), '');
        if (p != null && p.length >= 6 && !isRemoval) addTo(cv.projects, _cap(p));
      case 'home':
        final city = _grab(s, r"(?:habite|vis|reside)\s+(?:a |au |en )?([a-z\-]+)");
        if (city != null) setValue('ville', _cap(city), cv.city, (x) => cv.city = x);
    }
  }

  // Technologies et langues : reconnues partout dans le message.
  if (!isRemoval) {
    for (final e in _tech.entries) {
      final re = RegExp('(?<![a-z0-9+#.@/])${RegExp.escape(e.key)}(?![a-z0-9+#@])');
      if (re.hasMatch(lower.replaceAll(RegExp(r'\S+\.com\S*'), ''))) addTo(cv.skills, e.value);
    }
    final langs = RegExp(
        r'\b(arabe|francais|anglais|espagnol|allemand|amazigh)\b(?:\s*\(?\s*(courant|natif|maternel(?:le)?|intermediaire|debutant|[abc][12])\b)?');
    for (final m in langs.allMatches(lower)) {
      final name = m[1] == 'francais' ? 'Français' : _cap(m[1]!);
      if (cv.languages.any((l) => l.startsWith(name))) continue;
      cv.languages.add(m[2] == null ? name : '$name (${m[2]!.length == 2 ? m[2]!.toUpperCase() : m[2]})');
    }
  }

  if (cv.skills.length > skillsBefore) up.understood.add('${cv.skills.length - skillsBefore} compétence(s)');
  if (cv.projects.length > projectsBefore) up.understood.add('projet');
  if (cv.languages.length > langsBefore) up.understood.add('langues');

  _commands(cv, lower, up, isRemoval);
  _missing(cv, up);
  return up;
}

void _commands(Cv cv, String lower, Update up, bool isRemoval) {
  if (RegExp(r'plus court|raccourci|resume court').hasMatch(lower)) {
    cv.shortSummary = true;
    up.actions.add('résumé raccourci');
  }
  if (RegExp(r'resume complet|plus long|resume detaille').hasMatch(lower)) {
    cv.shortSummary = false;
    up.actions.add('résumé complet');
  }
  if (RegExp(r'sans projets?|(supprime|masque|enleve|retire) les projets?').hasMatch(lower)) {
    cv.showProjects = false;
    up.actions.add('projets masqués');
  } else if (RegExp(r'(avec|affiche les|remets les) projets?').hasMatch(lower)) {
    cv.showProjects = true;
    up.actions.add('projets affichés');
  }
  if (isRemoval) {
    final before = cv.skills.length;
    cv.skills.removeWhere((s) =>
        RegExp('(?<![a-z0-9])${RegExp.escape(_norm(s))}(?![a-z0-9+#])').hasMatch(lower));
    if (cv.skills.length < before) up.actions.add('compétence retirée');
  }
}

void _missing(Cv cv, Update up) {
  final needs = <(bool, String, String)>[
    (cv.name.isEmpty, 'votre nom', "je m'appelle Sara Amrani"),
    (cv.objective.isEmpty, 'le stage recherché', 'je cherche un PFE en mobile'),
    (cv.educations.isEmpty, 'votre formation', "étudiante en 4e année à l'ENIAD"),
    (cv.skills.isEmpty, 'vos compétences', 'je maîtrise Flutter et Git'),
    (cv.experiences.isEmpty, 'une expérience', "j'ai fait un stage chez Orange"),
    (cv.projects.isEmpty, 'un projet', "j'ai développé une application de stages"),
  ].where((n) => n.$1).take(3).toList();
  up.missing = [for (final n in needs) n.$2];
  up.hint = needs.isEmpty ? null : needs.first.$3;
}
