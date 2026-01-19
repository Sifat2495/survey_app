enum QuestionType {
  singleChoice,
  multipleChoice,
  rating,
  text,
}

extension QuestionTypeX on QuestionType {
  String toJson() => name;
  static QuestionType fromJson(String s) => QuestionType.values.byName(s);
}

class Survey {
  String id;
  String title;
  List<Question> questions;
  Survey({required this.id, required this.title, required this.questions});
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'questions': questions.map((q) => q.toJson()).toList(),
      };
  factory Survey.fromJson(Map<String, dynamic> j) => Survey(
        id: j['id'] as String,
        title: j['title'] as String,
        questions: (j['questions'] as List)
            .map((e) => Question.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class Question {
  String id;
  String text;
  QuestionType type;
  List<dynamic> options; // used for singleChoice, multipleChoice, rating
  int? ratingScale; // max rating for rating type
  Question({
    required this.id,
    required this.text,
    required this.type,
    this.options = const [],
    this.ratingScale,
  });
  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'type': type.toJson(),
        'options': options,
        if (ratingScale != null) 'ratingScale': ratingScale,
      };
  factory Question.fromJson(Map<String, dynamic> j) => Question(
        id: j['id'] as String,
        text: j['text'] as String,
        type: QuestionTypeX.fromJson(j['type'] as String? ?? 'singleChoice'),
        options: List<String>.from(j['options'] as List? ?? []),
        ratingScale: j['ratingScale'] as int?,
      );
}

class ResponseEntry {
  String surveyId;
  Map<String, dynamic> answers; // questionId -> answer (int for single/rating, List<int> for multiple, String for text)
  ResponseEntry({required this.surveyId, required this.answers});
  Map<String, dynamic> toJson() => {'surveyId': surveyId, 'answers': answers};
  factory ResponseEntry.fromJson(Map<String, dynamic> j) => ResponseEntry(
        surveyId: j['surveyId'] as String,
        answers: Map<String, dynamic>.from(j['answers'] as Map? ?? {}),
      );
}
