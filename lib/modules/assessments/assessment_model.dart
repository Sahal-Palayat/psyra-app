// assessment_model.dart
class Question {
  final String id;
  final String text;
  final List<Option> options;

  Question({required this.id, required this.text, required this.options});

  factory Question.fromJson(Map<String, dynamic> json) {
    List<Option> options = [];
    if (json['options'] != null) {
      options = (json['options'] as List).map((opt) {
        if (opt is String) {
          return Option(label: opt, value: 0);
        }
        return Option(
          label: opt['label'] ?? '',
          value: opt['score'] ?? 0,
        );
      }).toList();
    }
    return Question(
      id: json['id'] ?? '',
      text: json['text'] ?? json['question'] ?? '',
      options: options,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'options': options.map((opt) => opt.toJson()).toList(),
    };
  }
}

class Option {
  final String label;
  final int value;

  Option({required this.label, required this.value});

  factory Option.fromJson(Map<String, dynamic> json) {
    return Option(
      label: json['label'] ?? '',
      value: json['score'] ?? json['value'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'score': value,
    };
  }
}

class AssessmentResult {
  final int totalScore;
  final String severity;
  final String advice;
  final String title;
  final String concern;
  final List<Answer> answers;

  AssessmentResult({
    required this.totalScore,
    required this.severity,
    required this.advice,
    required this.title,
    required this.concern,
    required this.answers,
  });

  factory AssessmentResult.fromJson(Map<String, dynamic> json) {
    List<Answer> answers = [];
    if (json['answers'] != null) {
      answers = (json['answers'] as List).map((ans) => Answer.fromJson(ans)).toList();
    }
    return AssessmentResult(
      totalScore: json['score'] ?? 0,
      severity: json['severity'] ?? 'mild',
      advice: json['advice'] ?? '',
      title: json['title'] ?? '',
      concern: json['concern'] ?? '',
      answers: answers,
    );
  }
}

class Answer {
  final String questionId;
  final String questionText;
  final String selectedAnswer;
  final int selectedScore;

  Answer({
    required this.questionId,
    required this.questionText,
    required this.selectedAnswer,
    required this.selectedScore,
  });

  factory Answer.fromJson(Map<String, dynamic> json) {
    return Answer(
      questionId: json['questionId'] ?? '',
      questionText: json['questionText'] ?? '',
      selectedAnswer: json['selectedAnswer'] ?? '',
      selectedScore: json['selectedScore'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'questionId': questionId,
      'questionText': questionText,
      'selectedAnswer': selectedAnswer,
      'selectedScore': selectedScore,
    };
  }
}