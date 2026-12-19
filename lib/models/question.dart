import 'dart:math';

class Answer {
  final String text;
  final bool correct;

  const Answer({required this.text, required this.correct});

  factory Answer.fromJson(Map<String, dynamic> json) => Answer(
    text: (json['text'] ?? '').toString(),
    // Только строгое `true` считается правильным — защита от "true" строкой
    correct: json['correct'] == true,
  );
}

class Question {
  final int id;
  final String topic;
  final String text;
  final List<Answer> answers;
  final String comment;

  const Question({
    required this.id,
    required this.topic,
    required this.text,
    required this.answers,
    required this.comment,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    final rawAnswers = json['answers'];
    final answers = <Answer>[];
    if (rawAnswers is List) {
      for (final e in rawAnswers) {
        if (e is Map) {
          answers.add(Answer.fromJson(Map<String, dynamic>.from(e)));
        }
      }
    }

    return Question(
      id: _parseId(json['id']),
      topic: (json['topic'] ?? '').toString(),
      text: (json['question'] ?? '').toString().trim(),
      answers: answers,
      comment: (json['comment'] ?? '').toString(),
    );
  }

  static int _parseId(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse('$v') ?? 0;
  }

  ///Вопрос пригоден, если есть текст и хотя бы один правильный ответ
  ///Иначе он никогда не станет 'изученным' и  будет вечно висеть в пуле
  bool get isValid => text.isNotEmpty && answers.any((a) => a.correct);

  ///Возвращает копию вопроса с перемешанными ответами
  ///Оригинал не мутируется  - важно, т.к. пул вопросов переиспользуется
  ///между билетами
  Question stuffled(Random rnd) {
    final copy = List<Answer>.from(answers)..shuffle(rnd);
    return Question(
      id: id,
      topic: topic,
      text: text,
      answers: copy,
      comment: comment,
    );
  }
}
