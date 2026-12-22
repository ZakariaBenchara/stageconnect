import 'dart:convert';

class QuizQuestion {
  final int id;
  final String type;
  final String text;
  final List<String> options;
  final Set<String> correctAnswers;

  const QuizQuestion({
    required this.id,
    required this.type,
    required this.text,
    required this.options,
    required this.correctAnswers,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
    id: json['id'] as int,
    type: json['type'] as String,
    text: json['question'] as String,
    options: List<String>.from(json['options'] as List),
    correctAnswers: Set<String>.from(
      json['correctAnswers'] as List? ?? [json['correctAnswer'] as String],
    ),
  );

  bool isCorrect(Set<String> answers) =>
      answers.length == correctAnswers.length &&
      answers.containsAll(correctAnswers);
}

class Certification {
  final String id, title, description, difficulty;
  final int durationMinutes, passingScore, maxAttempts;
  final List<String> skills;
  final List<QuizQuestion> questions;

  const Certification({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.durationMinutes,
    required this.passingScore,
    required this.maxAttempts,
    required this.skills,
    required this.questions,
  });

  factory Certification.fromJson(Map<String, dynamic> json) {
    final questions = (json['questions'] as List)
        .map((item) => QuizQuestion.fromJson(item as Map<String, dynamic>))
        .toList();
    if (questions.isEmpty ||
        questions.map((q) => q.id).toSet().length != questions.length ||
        questions.any(
          (q) => !{
            'single_choice',
            'multiple_choice',
            'true_false',
          }.contains(q.type),
        )) {
      throw const FormatException('Questions de certification invalides.');
    }
    return Certification(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      difficulty: json['difficulty'] as String,
      durationMinutes: json['duration'] as int,
      passingScore: json['passingScore'] as int,
      maxAttempts: json['maxAttempts'] as int,
      skills: List<String>.from(json['skills'] as List),
      questions: questions,
    );
  }

  static List<Certification> decodeCatalog(String source) =>
      (jsonDecode(source) as List)
          .map((e) => Certification.fromJson(e as Map<String, dynamic>))
          .toList();
}

class CertificateRecord {
  final String id, userId, certificationId, certificationTitle, candidateName;
  final int score;
  final DateTime obtainedAt;
  const CertificateRecord({
    required this.id,
    required this.userId,
    required this.certificationId,
    required this.certificationTitle,
    required this.candidateName,
    required this.score,
    required this.obtainedAt,
  });
  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'certificationId': certificationId,
    'certificationTitle': certificationTitle,
    'candidateName': candidateName,
    'score': score,
    'obtainedAt': obtainedAt.toIso8601String(),
  };
  factory CertificateRecord.fromJson(Map<String, dynamic> j) =>
      CertificateRecord(
        id: j['id'],
        userId: j['userId'] as String? ?? '',
        certificationId: j['certificationId'],
        certificationTitle: j['certificationTitle'],
        candidateName: j['candidateName'],
        score: j['score'],
        obtainedAt: DateTime.parse(j['obtainedAt']),
      );
}

class AttemptRecord {
  final String userId;
  final String certificationId;
  final int score;
  final bool passed;
  final DateTime date;
  const AttemptRecord(
    this.userId,
    this.certificationId,
    this.score,
    this.passed,
    this.date,
  );
  Map<String, dynamic> toJson() => {
    'userId': userId,
    'certificationId': certificationId,
    'score': score,
    'passed': passed,
    'date': date.toIso8601String(),
  };
  factory AttemptRecord.fromJson(Map<String, dynamic> j) => AttemptRecord(
    j['userId'] as String? ?? '',
    j['certificationId'],
    j['score'],
    j['passed'],
    DateTime.parse(j['date']),
  );
}
