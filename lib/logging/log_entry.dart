//import 'package:flutter/foundation.dart';

enum LogLevel { info, warning, error }

class LogEntry {
  final int? id;
  final DateTime date;
  final LogLevel level;
  final String category;
  final String message;
  final String? details;

  LogEntry({
    this.id,
    required this.date,
    required this.level,
    required this.category,
    required this.message,
    this.details,
  });

  ///Преобразование в Map для SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'level': level.name.toUpperCase(), // INFO, WARNING, ERROR
      'category': category,
      'message': message,
      'details': details,
    };
  }

  ///Создание из Map(результат запроса SQLite)
  factory LogEntry.fromMap(Map<String, dynamic> map) {
    return LogEntry(
      id: map['id'] as int?,
      date: DateTime.parse(map['date'] as String),
      level: LogLevel.values.firstWhere(
        (e) => e.name.toUpperCase() == (map['level'] as String),
        orElse: () => LogLevel.info,
      ),
      category: map['category'] as String,
      message: map['message'] as String,
      details: map['details'] as String?,
    );
  }

  /// Для экспорта в JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'level': level.name.toUpperCase(),
    'category': category,
    'message': message,
    'details': details,
  };

  @override
  String toString() =>
      'LogEntry(id: $id, date: $date, level: $level, category: $category, message: $message)';
}
