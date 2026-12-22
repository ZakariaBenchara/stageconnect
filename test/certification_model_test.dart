import 'package:flutter_test/flutter_test.dart';
import 'package:stageconnect/models/certification.dart';

void main() {
  const source = '''[
    {"id":"demo","title":"Démo","description":"Quiz test","difficulty":"Débutant",
     "duration":5,"passingScore":50,"maxAttempts":2,"skills":["Dart"],"questions":[
      {"id":1,"type":"single_choice","question":"Une ?","options":["oui","non"],"correctAnswer":"oui"},
      {"id":2,"type":"multiple_choice","question":"Deux ?","options":["A","B","C"],"correctAnswers":["A","C"]},
      {"id":3,"type":"true_false","question":"Vrai ?","options":["Vrai","Faux"],"correctAnswer":"Vrai"}
     ]}
  ]''';

  test('charge les trois formats de questions et corrige les sélections', () {
    final certification = Certification.decodeCatalog(source).single;
    expect(certification.questions, hasLength(3));
    expect(certification.questions[0].isCorrect({'oui'}), isTrue);
    expect(certification.questions[1].isCorrect({'A', 'C'}), isTrue);
    expect(certification.questions[1].isCorrect({'A'}), isFalse);
    expect(certification.questions[2].isCorrect({'Faux'}), isFalse);
  });

  test('rejette les types de question inconnus', () {
    expect(
      () => Certification.decodeCatalog(
        source.replaceAll('true_false', 'unknown'),
      ),
      throwsFormatException,
    );
  });
}
