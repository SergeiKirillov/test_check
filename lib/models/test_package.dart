import 'question.dart';

class TestPackage {
  final String fileName; // имя файла в папке tests (ключ прогресса)
  final String path; // абсолютный путь
  final String title; // название теста (из JSON или из имени файла)
  final List<Question> questions;
  final int skipped; // сколько вопросов отброшено как некорректные
  final String? error; // ошибка разбора, если файл частично битый

  const TestPackage({
    required this.fileName,
    required this.path,
    required this.title,
    required this.questions,
    required this.skipped,
    this.error,
  });

  bool get hasQuestions => questions.isNotEmpty;

  /// Прогресс сколько вопросов файла уже изучено
  int learnedCount(Set<int> learnedIds) =>
      questions.where((q) => learnedIds.contains(q.id)).length;
}
