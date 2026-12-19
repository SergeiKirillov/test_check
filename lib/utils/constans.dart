class AppConstants {
  ///ГЛОБАЛЬНАЯ ПЕРЕМЕННАЯ,
  ///Строго задаёт кол-во вопросов в одном билете
  ///Меняем только здесь - все приложение берёт значение отсюда
  ///

  static const int questionsPerTicket = 10;

  static const String appFolderName = 'testcheck';
  static const String testsFolderName = 'tests';
  static const String stateFolderName = 'state';
  static const String logsFolderName = 'logs';
  static const String logFileName = 'testcheck.log';

  //После 1 Мб лог ротируется в testchaeck.log.old
  static const int maxLogSizeBytes = 1024 * 1024;
}
