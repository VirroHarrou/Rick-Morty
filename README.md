# Rick and Morty Flutter App

Проект Flutter для отображения информации о персонажах вселенной Rick and Morty.

## Требования

- Flutter SDK (версия, совместимая с Dart 3.6.1+)
- Dart 3.6.1 или выше

## Установка и запуск

1. Клонируйте репозиторий:
```bash
git clone <repository-url>
cd rick_and_morty
```
2. Установите зависимости:
```bash
flutter pub get
```
3. Запустите приложение:
```bash
flutter run
```

## Генерация кода

Для генерации адаптеров Hive выполните:
```bash
flutter packages pub run build_runner build
```

## Используемые пакеты

### Основные зависимости:

- cached_network_image: ^3.4.1 - Кэширование изображений. 
- connectivity_plus: ^6.1.5 - Мониторинг сетевого подключения. 
- flutter_bloc: ^9.1.1 - Управление состоянием. 
- flutter_inset_shadow: ^2.0.3 - Стили теней. 
- graphql_flutter: ^5.2.1 - Работа с GraphQL API. 
- hive: ^2.2.3 - Локальная база данных. 
- hive_flutter: ^1.1.0 - Интеграция Hive с Flutter. 

### Dev зависимости:

- flutter_lints: ^5.0.0 - Статический анализ кода. 
- build_runner: ^2.4.15 - Генерация кода. 
- hive_generator: ^2.0.1 - Генерация адаптеров Hive. 

## Сборка релизной версии

Для android
```bash
flutter build apk
```
Для iOS
```bash
flutter build ios
```