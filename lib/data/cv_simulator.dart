class Experience {
  final String role;
  final String company;
  final String period;
  const Experience({required this.role, required this.company, this.period = ''});
}

class Education {
  final String degree;
  final String school;
  final String detail;
  const Education({required this.degree, this.school = '', this.detail = ''});
}

class Cv {
  String name = '';
  String title = '';
  String objective = '';
  String email = '';
  String phone = '';
  String city = '';
  bool shortSummary = false;
  bool showProjects = true;
  final List<Experience> experiences = [];
  final List<Education> educations = [];
  final List<String> skills = [];
  final List<String> projects = [];
  final List<String> languages = [];

  String get displayName => name.isEmpty ? '[Votre nom]' : name;

  String get contactLine =>
      [email, phone, city].where((e) => e.isNotEmpty).join('  |  ');

  String get summaryText {
    if (title.isEmpty &&
        educations.isEmpty &&
        objective.isEmpty &&
        experiences.isEmpty &&
        skills.isEmpty) {
      return '';
    }
    final parts = <String>[];
    var first = title.isEmpty ? 'Candidat motivé' : title;
    if (educations.isNotEmpty) {
      final e = educations.first;
      if (e.school.isNotEmpty) first += ' à ${e.school}';
      if (e.detail.isNotEmpty) first += ' (${e.detail})';
    }
    parts.add('$first.');
    if (objective.isNotEmpty) parts.add('$objective.');
    if (experiences.isNotEmpty) {
      final e = experiences.first;
      parts.add('Expérience : ${e.role.toLowerCase()} chez ${e.company}.');
    }
    if (skills.isNotEmpty) {
      parts.add('Compétences clés : ${skills.take(3).join(', ')}.');
    }
    return shortSummary ? parts.take(2).join(' ') : parts.join(' ');
  }

  Cv copy() {
    final c = Cv()
      ..name = name
      ..title = title
      ..objective = objective
      ..email = email
      ..phone = phone
      ..city = city
      ..shortSummary = shortSummary
      ..showProjects = showProjects;
    c.experiences.addAll(experiences);
    c.educations.addAll(educations);
    c.skills.addAll(skills);
    c.projects.addAll(projects);
    c.languages.addAll(languages);
    return c;
  }
}

class Update {
  final List<String> understood = [];
  final List<String> actions = [];
  List<String> missing = [];
  String? hint;
  int skillsAdded = 0;
  int projectsAdded = 0;
  int languagesAdded = 0;

  bool get changed => understood.isNotEmpty || actions.isNotEmpty;
}

// ---------- Outils ----------

String _cap(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

String _titleCase(String s) => s.split(' ').map(_cap).join(' ');

bool _addUnique(List<String> list, String item) {
  if (item.isEmpty) return false;
  if (list.any((e) => e.toLowerCase() == item.toLowerCase())) return false;
  list.add(item);
  return true;
}

const Map<String, String> _tech = {
  'flutter': 'Flutter', 'dart': 'Dart', 'python': 'Python', 'java': 'Java',
  'javascript': 'JavaScript', 'typescript': 'TypeScript', 'react': 'React',
  'node': 'Node.js', 'nodejs': 'Node.js', 'php': 'PHP', 'laravel': 'Laravel',
  'sql': 'SQL', 'mysql': 'MySQL', 'mongodb': 'MongoDB', 'git': 'Git',
  'github': 'GitHub', 'docker': 'Docker', 'linux': 'Linux', 'html': 'HTML',
  'css': 'CSS', 'c++': 'C++', 'c#': 'C#', 'kotlin': 'Kotlin',
  'swift': 'Swift', 'firebase': 'Firebase', 'provider': 'Provider',
  'pandas': 'Pandas', 'tensorflow': 'TensorFlow', 'figma': 'Figma',
  'wireshark': 'Wireshark', 'angular': 'Angular', 'vue': 'Vue.js',
  'excel': 'Excel', 'django': 'Django', 'flask': 'Flask',
};

const Set<String> _notNames = {
  'étudiant', 'etudiant', 'ingénieur', 'ingenieur', 'développeur',
  'developpeur', 'marocain', 'marocaine', 'un', 'une', 'en', 'à', 'et',
  'je', 'le', 'la', 'de', 'diplômé', 'technicien',
};

const String _nameTok = r'''[A-ZÀ-Ý0-9][A-Za-zÀ-ÿ0-9&\-]*''';

final RegExp _nameRe = RegExp(
  r'''(?:[Jj]e m['’]appelle|[Mm]on nom (?:complet )?(?:est|c['’]est)|[Mm]oi c['’]est|[Nn]om\s*:|[Jj]e suis)\s+([A-ZÀ-Ý][A-Za-zÀ-ÿ\-]+(?:\s+[A-ZÀ-Ý][A-Za-zÀ-ÿ\-]+){0,2})''',
);
final RegExp _nameLowRe = RegExp(
  r'''(?:je m['’]appelle|mon nom est)\s+([a-zà-ÿ\-]+)''',
  caseSensitive: false,
);
final RegExp _emailRe = RegExp(r'[\w.+\-]+@[\w\-]+\.[\w.\-]+');
final RegExp _phoneRe = RegExp(r'\+?\d[\d .\-]{8,}\d');
final RegExp _cityRe = RegExp(
  r'''(?:[Jj]['’]habite|[Jj]e vis|[Bb]asée?|[Rr]ésid\w+)\s+(?:à|a|au|en)\s+([A-ZÀ-Ý][A-Za-zÀ-ÿ\-]+(?:\s+[A-ZÀ-Ý][A-Za-zÀ-ÿ\-]+)?)''',
);

final RegExp _statusRe = RegExp(
  r'''je suis\s+(?:un\s+|une\s+|actuellement\s+)?((?:étudiant|etudiant|élève|eleve|ingénieur|ingenieur|développeur|developpeur|diplômé|diplome|technicien)[^.,;\n]*)''',
  caseSensitive: false,
);
final RegExp _cutRe = RegExp(
  r'''\s+(?:à|au|aux|en|dans|et|chez|depuis|de|a)(?=[\s'’]|$)''',
  caseSensitive: false,
);

final RegExp _searchRe = RegExp(
  r'cherche|recherche|souhaite|voudrais|aimerais|postuler|intéress|interess|objectif|\bvise\b',
);
final RegExp _pastRe = RegExp(
  r'''j['’]ai|ai (?:fait|effectué|effectue|réalisé|realise|travaillé|travaille|été)|ancien|déjà|dernier|précédent''',
);
final RegExp _expWordRe = RegExp(
  r'stage|stagiaire|travaill|alternance|expérience|experience|emploi|\bjob\b|freelance|bénévol|benevol',
);

final RegExp _companyRe = RegExp(
  r'(?:[Cc]hez|[Ee]ntreprise|[Ss]ociété|[Ss]ociete)\s+(' +
      _nameTok +
      r'(?:\s+' +
      _nameTok +
      r'){0,2})',
);
final RegExp _companyLowRe = RegExp(r'[Cc]hez\s+([a-zà-ÿ0-9\-]+)');
const Set<String> _notCompanies = {
  'un', 'une', 'le', 'la', 'les', 'des', 'mon', 'ma', 'nous', 'eux', 'moi',
  'lui', 'elle', 'nos', 'ses', 'son', 'sa', 'ce', 'cette', 'mes',
};

final RegExp _domainRe = RegExp(
  r'''(?:stage|pfe|alternance|emploi|poste)\s+(?:de\s+\d+\s*(?:mois|semaines?)\s+)?(?:en\s+|dans\s+|d['’]|de\s+|du\s+)([^,.;]+?)(?=\s+(?:chez|à|pendant|durant|pour|depuis)(?=\s)|[,.;]|$)''',
  caseSensitive: false,
);
final RegExp _roleRe = RegExp(
  r'''(?:en tant qu(?:e|['’])\s*|comme\s+|poste d(?:e|['’])\s*)(?:un\s+|une\s+)?([^,.;]+?)(?=\s+(?:chez|à|pendant|durant|depuis|en|dans)(?=\s)|[,.;]|$)''',
  caseSensitive: false,
);

final RegExp _eduRe = RegExp(
  r'étudi|etudi|ingénieur|ingenieur|filière|filiere|école|ecole|université|universite|licence|master|cycle|diplôm|diplom|bachelor|\bdut\b|\bbts\b|faculté|lycée',
);
final RegExp _studyRe = RegExp(
  r'étudi|etudi|filière|filiere|licence|master|cycle|diplôm|diplom|bachelor|année|annee',
);
final RegExp _schoolRe = RegExp(
  r'''(?<![A-Za-zÀ-ÿ])(?:à|au|aux)\s+(?:l['’]|la\s+|le\s+|les\s+)?([A-ZÀ-Ý][A-Za-zÀ-ÿ0-9\-]*(?:\s+[A-ZÀ-Ý][A-Za-zÀ-ÿ0-9\-]*){0,3})''',
);
final RegExp _degreeRe = RegExp(
  r'cycle ingénieur|cycle ingenieur|ingénieur|ingenieur|licence|master|bachelor|\bdut\b|\bbts\b|doctorat',
);
final RegExp _yearRe = RegExp(
  r'(\d)\s*(?:e|ème|eme|ère|ere|er)?\s*(?:année|annee)',
);
final RegExp _fieldRe = RegExp(r'[Ff]ili[èe]re\s+([A-Za-z0-9]+)');

final RegExp _skillListRe = RegExp(
  r'(?:compétences?|competences?|maîtrise|maitrise|connais|utilise|technologies?|outils?|skills?)(?=[\s:=])\s*(?:principales?|clés|cles)?\s*(?::|=|sont|est)?\s*(.+)',
  caseSensitive: false,
);
final RegExp _projectRe = RegExp(
  r'(?:projets?\s*(?:de fin d[’' "'" r']études|pfe)?|développé|developpé|réalisé|realisé|créé|conçu|concu)\s*:?\s*(.+)',
  caseSensitive: false,
);
final RegExp _langTriggerRe =
RegExp(r'langue|parle|maîtris|maitris|courant|niveau|natif|bilingue');
final RegExp _langRe = RegExp(
  r'(arabe|français|francais|anglais|espagnol|allemand|italien|amazigh|tamazight)\s*(?:\(?\s*(courant|natif|native|intermédiaire|intermediaire|débutant|debutant|[abc][12]|technique|scolaire)\s*\)?)?',
  caseSensitive: false,
);

String _stripLead(String s) {
  var t = s.trim();
  final re = RegExp(
    r'''^(?:(?:bien|très|tres|assez|un peu|en|la|le|les|du|de|des)\s+|[ld]['’])''',
    caseSensitive: false,
  );
  var prev = '';
  while (prev != t) {
    prev = t;
    t = t.replaceFirst(re, '').trim();
  }
  return t;
}

List<String> _companies(String s) {
  final found = <String>[];
  for (final m in _companyRe.allMatches(s)) {
    _addUnique(found, m.group(1)!.trim());
  }
  if (found.isEmpty) {
    for (final m in _companyLowRe.allMatches(s)) {
      final w = m.group(1)!;
      if (!_notCompanies.contains(w.toLowerCase())) {
        _addUnique(found, _cap(w));
      }
    }
  }
  return found;
}

String? _domainOf(String s) {
  final d = _domainRe.firstMatch(s)?.group(1)?.trim();
  if (d == null || d.isEmpty || RegExp(r'^\d').hasMatch(d)) return null;
  return d;
}

String _periodOf(String s) {
  final parts = <String>[];
  final y = RegExp(r'\b(20\d{2})\b').firstMatch(s)?.group(1);
  if (y != null) parts.add(y);
  final d = RegExp(r'(\d+)\s*(mois|semaines?|ans?)', caseSensitive: false)
      .firstMatch(s);
  if (d != null) parts.add('${d.group(1)} ${d.group(2)!.toLowerCase()}');
  return parts.join(', ');
}

String _roleOf(String s, String l) {
  final r = _roleRe.firstMatch(s)?.group(1)?.trim();
  if (r != null && r.isNotEmpty) return _cap(r);
  var base = 'Expérience';
  if (l.contains('pfe')) {
    base = 'Stage PFE';
  } else if (l.contains('stage') || l.contains('stagiaire')) {
    base = 'Stage';
  } else if (l.contains('alternance')) {
    base = 'Alternance';
  } else if (l.contains('freelance')) {
    base = 'Freelance';
  }
  final d = _domainOf(s);
  return d != null ? '$base en $d' : base;
}

String? _extractName(String text) {
  for (final m in _nameRe.allMatches(text)) {
    final n = m.group(1)!.trim();
    if (_notNames.contains(n.split(' ').first.toLowerCase())) continue;
    return _titleCase(n);
  }
  final low = _nameLowRe.firstMatch(text)?.group(1);
  if (low != null && !_notNames.contains(low.toLowerCase())) {
    return _titleCase(low);
  }
  return null;
}

// ---------- Analyse d'un message ----------

Update processMessage(Cv cv, String raw) {
  final up = Update();
  final text = raw.trim();
  final lower = text.toLowerCase();

  // Contact
  final email = _emailRe.firstMatch(text)?.group(0);
  if (email != null && cv.email != email) {
    cv.email = email;
    up.understood.add('e-mail');
  }
  final phone = _phoneRe.firstMatch(text)?.group(0)?.trim();
  if (phone != null && cv.phone != phone) {
    cv.phone = phone;
    up.understood.add('téléphone');
  }
  final city = _cityRe.firstMatch(text)?.group(1);
  if (city != null && cv.city != city) {
    cv.city = city;
    up.understood.add('ville : $city');
  }

  // Nom
  final name = _extractName(text);
  if (name != null && cv.name != name) {
    cv.name = name;
    up.understood.add('nom : $name');
  }

  // Phrase par phrase
  final sentences = text
      .split(RegExp(r'(?<=[.!?])\s+|\n+'))
      .where((s) => s.trim().isNotEmpty)
      .toList();
  for (final s in sentences) {
    _readSentence(cv, s, up);
  }

  // Technologies reconnues n'importe où dans le texte
  _tech.forEach((key, label) {
    final re = RegExp(
      '(?<![A-Za-z0-9+#])${RegExp.escape(key)}(?![A-Za-z0-9+#])',
      caseSensitive: false,
    );
    if (re.hasMatch(lower) && _addUnique(cv.skills, label)) up.skillsAdded++;
  });

  if (up.skillsAdded > 0) {
    up.understood.add('${up.skillsAdded} compétence(s)');
  }
  if (up.projectsAdded > 0) {
    up.understood.add('${up.projectsAdded} projet(s)');
  }
  if (up.languagesAdded > 0) up.understood.add('langues');

  _readCommands(cv, lower, up);

  _computeMissing(cv, up);
  return up;
}

void _readSentence(Cv cv, String s, Update up) {
  final l = s.toLowerCase();
  final searching = _searchRe.hasMatch(l);
  final past = _pastRe.hasMatch(l);
  final companies = _companies(s);
  final isExperience =
      _expWordRe.hasMatch(l) && companies.isNotEmpty && (!searching || past);

  // Statut : « je suis étudiant ingénieur ... »
  final st = _statusRe.firstMatch(s)?.group(1);
  if (st != null) {
    var t = st.trim();
    final cut = _cutRe.firstMatch(t);
    if (cut != null) t = t.substring(0, cut.start);
    t = _cap(t.trim());
    if (t.isNotEmpty && cv.title != t) {
      cv.title = t;
      up.understood.add('statut : $t');
    }
  }

  // Objectif : « je cherche un stage de 2 mois en ... »
  if (searching) {
    final kindMatch =
    RegExp(r'(stage|pfe|alternance|emploi|poste)').firstMatch(l);
    if (kindMatch != null) {
      final kind = kindMatch.group(1)!;
      final article = kind == 'alternance' ? 'une' : 'un';
      final label = kind == 'pfe' ? 'PFE' : kind;
      final dur = RegExp(r'(\d+)\s*(mois|semaines?)').firstMatch(l);
      final domain = _domainOf(s);
      final obj = StringBuffer('Recherche $article $label');
      if (dur != null) obj.write(' de ${dur.group(1)} ${dur.group(2)}');
      if (domain != null) obj.write(' en $domain');
      if (cv.objective != obj.toString()) {
        cv.objective = obj.toString();
        up.understood.add('objectif : ${cv.objective.toLowerCase()}');
      }
    }
  }

  // Formation
  if (_eduRe.hasMatch(l) && !isExperience) {
    final school = _schoolRe.firstMatch(s)?.group(1)?.trim();
    final degreeRaw = _degreeRe.firstMatch(l)?.group(0);
    if (school != null || (degreeRaw != null && _studyRe.hasMatch(l))) {
      var degree = 'Formation';
      if (degreeRaw != null) {
        degree = degreeRaw.contains('ing')
            ? 'Cycle ingénieur'
            : (degreeRaw == 'dut' || degreeRaw == 'bts')
            ? degreeRaw.toUpperCase()
            : _cap(degreeRaw);
      }
      final details = <String>[];
      final y = _yearRe.firstMatch(l)?.group(1);
      if (y != null) details.add('${y}e année');
      final f = _fieldRe.firstMatch(s)?.group(1);
      if (f != null) details.add('filière $f');

      final exists = cv.educations.any((e) =>
      e.school.toLowerCase() == (school ?? '').toLowerCase() &&
          e.degree == degree);
      if (!exists) {
        cv.educations.add(Education(
          degree: degree,
          school: school ?? '',
          detail: details.join(', '),
        ));
        up.understood.add('formation${school != null ? ' : $school' : ''}');
      }
    }
  }

  // Expérience : « j'ai fait un stage chez ... »
  if (isExperience) {
    final role = _roleOf(s, l);
    final period = _periodOf(s);
    for (final c in companies) {
      final exists = cv.experiences
          .any((e) => e.company.toLowerCase() == c.toLowerCase());
      if (!exists) {
        cv.experiences
            .add(Experience(role: role, company: c, period: period));
        up.understood.add('expérience chez $c');
      }
    }
  }

  // Liste de compétences : « mes compétences : A, B et C »
  final skillPart = _skillListRe.firstMatch(s)?.group(1);
  if (skillPart != null) {
    for (final raw in skillPart.split(RegExp(r'\s*(?:,|;|/|\bet\b|\bou\b)\s*'))) {
      final t = _stripLead(raw.replaceAll(RegExp(r'[.!?]+$'), ''));
      if (t.isEmpty || t.length > 28 || t.split(RegExp(r'\s+')).length > 3) {
        continue;
      }
      final label = _tech[t.toLowerCase()] ?? _cap(t);
      if (_addUnique(cv.skills, label)) up.skillsAdded++;
    }
  }

  // Projets
  if (!isExperience || l.contains('projet')) {
    final rest = _projectRe.firstMatch(s)?.group(1);
    if (rest != null) {
      var p = _stripLead(rest.replaceAll(RegExp(r'[.!?]+$'), ''));
      if (p.length > 140) p = p.substring(0, 140);
      if (p.length >= 6 && _addUnique(cv.projects, _cap(p))) {
        up.projectsAdded++;
      }
    }
  }

  // Langues
  if (_langTriggerRe.hasMatch(l)) {
    for (final m in _langRe.allMatches(s)) {
      var lang = m.group(1)!.toLowerCase();
      if (lang == 'francais') lang = 'français';
      var label = _cap(lang);
      final level = m.group(2);
      if (level != null) {
        label += ' (${RegExp(r'^[abc][12]$', caseSensitive: false).hasMatch(level) ? level.toUpperCase() : level.toLowerCase()})';
      }
      if (_addUnique(cv.languages, label)) up.languagesAdded++;
    }
  }
}

void _readCommands(Cv cv, String lower, Update up) {
  if (RegExp(r'plus court|raccourci|résumé court|resume court')
      .hasMatch(lower)) {
    cv.shortSummary = true;
    up.actions.add('résumé raccourci');
  }
  if (RegExp(r'résumé complet|resume complet|plus long|résumé détaillé')
      .hasMatch(lower)) {
    cv.shortSummary = false;
    up.actions.add('résumé complet');
  }
  if (RegExp(r'sans projets?|supprime les projets?|masque les projets?|enlève les projets?')
      .hasMatch(lower)) {
    cv.showProjects = false;
    up.actions.add('projets masqués');
  } else if (RegExp(r'avec projets?|affiche les projets?|ajoute les projets?|remets les projets?')
      .hasMatch(lower)) {
    cv.showProjects = true;
    up.actions.add('projets affichés');
  }

  const skip = {'les', 'la', 'le', 'mon', 'ma', 'mes', 'un', 'une', 'des', 'tous', 'l'};

  final add = RegExp(r'ajoute\s+(?:la compétence\s+)?([\w+#.]+)').firstMatch(lower);
  if (add != null && !skip.contains(add.group(1))) {
    final k = add.group(1)!;
    final label = _tech[k] ?? _cap(k);
    if (_addUnique(cv.skills, label)) up.actions.add('compétence « $label » ajoutée');
  }

  final rem = RegExp(r'(?:retire|enlève|enleve|supprime|enlever)\s+(?:la compétence\s+)?([\w+#.]+)')
      .firstMatch(lower);
  if (rem != null && !skip.contains(rem.group(1))) {
    final k = rem.group(1)!;
    final before = cv.skills.length;
    cv.skills.removeWhere((s) => s.toLowerCase() == k);
    if (cv.skills.length < before) up.actions.add('compétence « $k » retirée');
  }
}

void _computeMissing(Cv cv, Update up) {
  final missing = <String>[];
  String? hint;
  void need(bool cond, String label, String example) {
    if (!cond) return;
    missing.add(label);
    hint ??= example;
  }

  need(cv.name.isEmpty, 'votre nom', "Je m'appelle Prénom Nom");
  need(cv.objective.isEmpty, 'le stage recherché',
      'Je cherche un stage de 2 mois en développement mobile');
  need(cv.educations.isEmpty, 'votre formation',
      "Je suis étudiant ingénieur en 4e année à l'ENIAD");
  need(cv.skills.isEmpty, 'vos compétences',
      'Mes compétences : Flutter, Dart, Git');
  need(cv.experiences.isEmpty, 'une expérience',
      "J'ai fait un stage chez Orange pendant 2 mois");
  need(cv.projects.isEmpty, 'un projet',
      "J'ai développé une application de suivi de stages");

  up.missing = missing.take(3).toList();
  up.hint = hint;
}