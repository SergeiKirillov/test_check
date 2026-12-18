//import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'log_entry.dart';

class LogDatabase {
  static const _dbName = 'testcheck_logs.db';
  static const _tableName = 'logs';
  static const _dbVersion = 1;

  //Singleton
  static final LogDatabase _instance = LogDatabase._internal();
  factory LogDatabase() => _instance;
  LogDatabase._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(path, version: _dbVersion, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        level TEXT NOT NULL,
        category TEXT NOT NULL,
        message TEXT NOT NULL,
        details TEXT
      )
    ''');
    // Индексы для ускорения фильтрации и сортировки
    await db.execute('CREATE INDEX idx_logs_date ON $_tableName (date DESC)');
    await db.execute('CREATE INDEX idx_logs_level ON $_tableName (level)');
    await db.execute(
      'CREATE INDEX idx_logs_category ON $_tableName (category)',
    );
  }

  //------------------------------------------------------------------------------
  //1.Добавление записи (Использует INSERT с ConflictAlgorithm.replace)
  //------------------------------------------------------------------------------
  Future<int> addLog(LogEntry entry) async {
    final db = await database;
    return await db.insert(
      _tableName,
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  //-------------------------------------------------------------------------------
  // 2. Загрузка записей (с сортировкой по дате: новые -> старые)
  // -. НОВЫЕ ЗАПИСИ СВЕРХУ
  // 3. Фильтрация по уровню -- getLogs(level: LogLevel.error) - Добавляет условие level = ?.
  // 4. Фильтрация по категории -- getLogs(category: 'network')	Добавляет условие category = ?.
  //-------------------------------------------------------------------------------

  Future<List<LogEntry>> getLogs({LogLevel? level, String? category}) async {
    final db = await database;

    final whereParts = <String>[];
    final whereArgs = <dynamic>[];

    if (level != null) {
      whereParts.add('level = ?');
      whereArgs.add(level.name.toUpperCase());
    }
    if (category != null && category.isNotEmpty) {
      whereParts.add('category = ?');
      whereArgs.add(category);
    }
    final where = whereParts.isNotEmpty
        ? 'WHERE ${whereParts.join(' AND ')}'
        : null;

    final maps = await db.query(
      _tableName,
      where: where,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'date DESC, id DESC', //новые записи сверху
    );

    return maps.map((map) => LogEntry.fromMap(map)).toList();
  }

  //-----------------------------------------------------------------------------------
  // 5. Удаление старых записей
  // deleteOldLogs(olderThan: Duration(days: 30)) 	Удаляет записи с date < cutoff.
  //-----------------------------------------------------------------------------------
  /// Удаляет записи старые [olderThan] (например, Duration(days:30)).
  Future<int> deleteOldLogs({Duration? olderThan}) async {
    if (olderThan == null) return 0;
    final db = await database;
    final cutoff = DateTime.now().subtract(olderThan);
    return await db.delete(
      _tableName,
      where: 'date < ?',
      whereArgs: [cutoff.toIso8601String()],
    );
  }

  ///Алтернатива: удалить все записи, кроме последних [keepCount].
  ///keepLatestLogs(100)	Оставляет только последние N записей.
  Future<int> keepLatestLogs(int keepCount) async {
    final db = await database;
    //Получаем id записей, которые нужно оставить
    final keepMaps = await db.query(
      _tableName,
      columns: ['id'],
      orderBy: 'data DESC',
      limit: keepCount,
    );
    final keepIds = keepMaps.map((m) => m['id'] as int).toList();
    if (keepIds.isEmpty) return 0;

    final placeholders = List.filled(keepIds.length, '?').join(',');
    return await db.delete(
      _tableName,
      where: 'id NOT IN ($placeholders)',
      whereArgs: keepIds,
    );
  }

  /// Полная очистка журнала (для отладки)
  Future<void> clearAll() async {
    final db = await database;
    await db.delete(_tableName);
  }
}
