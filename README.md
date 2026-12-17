# test_check

A new Flutter project.

## Getting Started

### v 1.0.1 1 
- Добавлена функция формирования информации о версии 
    - `dart run tool/generate_build_info.dart` - формируем файл c датой и временем (assets/build_info.json)
    - `pubspec.yaml` - указана версия и сборка - стр 19 -> `version: 1.0.1+2`
    
    `flutter run -d linux` - Запуск на Linux
    `flutter run -d linux --release` - Запуск на Linux в release
    `flutter run' - Запуск на Андроид


### v 1.0.1 2
- Добавление журнала лога 
- Добавление окна для просмотра логов
- Сортировка журнала логов по дате, уровню и категории уведомлений

1. Модель записи файл lib/logging/log_entry.dart
2. База данных журнала (Singleton)
