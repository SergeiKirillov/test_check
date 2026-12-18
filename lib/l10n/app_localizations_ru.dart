// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'ТестCheck';

  @override
  String get homeTitle => 'Start Page';

  @override
  String get welcomeMessage => 'Добро пожаловать в ТестCheck';

  @override
  String get menu => 'Меню';

  @override
  String get about => 'О программе';

  @override
  String get version => 'Версия';

  @override
  String get build => 'Сборка';

  @override
  String get buildDate => 'Дата сборки';

  @override
  String get buildTime => 'Время сборки';

  @override
  String get aboutScreenTitle => 'О программе';

  @override
  String get log => 'Журнал событий';
}
