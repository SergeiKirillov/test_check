import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
//import 'package:test_check/l10n/app_localizations_en.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show databaseFactoryFfi, sqfliteFfiInit;

import 'l10n/app_localizations.dart';
import 'screens/home_scrren.dart';

import 'logging/log_database.dart';
import "logging/log_entry.dart";

//import 'screens/about_screen.dart';

void main() async {
  // 1. Инициализируем биндинги Flutter (обязательно до плагинов)
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Для Windows и Linux включаем FFI-фабрику
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux)) {
    sqfliteFfiInit(); // инициализация FFI (на Windows — обязательно)
    databaseFactory = databaseFactoryFfi; // подменяем глобальную фабрику
  }

  final logger = LogDatabase();

  //Пример добавления записей
  await logger.addLog(
    LogEntry(
      date: DateTime.now(),
      level: LogLevel.info,
      category: 'app',
      message: 'Приложение запущено',
    ),
  );

  await logger.addLog(
    LogEntry(
      date: DateTime.now(),
      level: LogLevel.warning,
      category: 'network',
      message: 'Медленное соединение',
      details: 'Задержка ответа сервера 5 секунд',
    ),
  );

  //Удаление записей старше 30 дней
  await logger.deleteOldLogs(olderThan: const Duration(days: 30));

  runApp(const TestCheckApp());
}

class TestCheckApp extends StatelessWidget {
  const TestCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ru')],
      locale: const Locale('ru'),
      home: const HomeScreen(),
    );
  }
}
