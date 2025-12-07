# Захвати Меня - Мобильная версия

Мобильная версия игры "Захвати Меня" на Flutter + Flame для Android.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

## Требования

- Flutter SDK 3.6.0 или выше
- Android SDK (для сборки Android приложения)
- Android Studio или VS Code с расширениями Flutter

## Установка и запуск

1. Установите зависимости:
```bash
flutter pub get
```

2. Настройте конфигурацию для разработки:

   **Для подписи Android приложения (опционально, только для release сборки):**
   - Скопируйте `android/key.properties.example` в `android/key.properties`
   - Заполните реальными значениями для вашего keystore:
     ```properties
     storePassword=ваш_пароль_хранилища
     keyPassword=ваш_пароль_ключа
     keyAlias=ваш_алиас_ключа
     storeFile=../keystore.jks
     ```
   - Создайте keystore файл, если его нет:
     ```bash
     keytool -genkey -v -keystore android/keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias ваш_алиас_ключа
     ```
   
   **Для настройки рекламы (опционально):**
   - Откройте `lib/utils/config.dart`
   - Замените `adUnitId` на ваш реальный Ad Unit ID из Yandex Mobile Ads
   - Для тестирования можно использовать тестовый ID: `'demo-banner-yandex'`

3. Подключите Android устройство или запустите эмулятор

4. Запустите приложение:
```bash
flutter run
```

## Документация

- [ARCHITECTURE.md](ARCHITECTURE.md) - Архитектурные принципы и структура проекта
- [RULES.md](RULES.md) - Правила разработки и стандарты кодирования

## Структура проекта

```
lib/
├── main.dart                    # Точка входа приложения
├── game/
│   ├── zahvati_mena_game.dart  # Основной класс игры
│   ├── components/              # Игровые компоненты
│   │   ├── player.dart
│   │   ├── obstacle.dart
│   │   ├── star.dart
│   │   ├── boss.dart
│   │   ├── background.dart
│   │   └── ground.dart
│   ├── managers/                # Менеджеры
│   │   ├── ui_manager.dart
│   │   ├── sound_manager.dart
│   │   ├── particle_manager.dart
│   │   └── save_manager.dart
│   └── systems/                 # Игровые системы
│       ├── game_level.dart
│       ├── obstacle_level.dart
│       ├── boss_level.dart
│       └── level_context.dart
└── utils/
    ├── constants.dart          # Константы игры
    └── config.dart             # Конфигурация приложения (Ad Unit ID и др.)
```

## Особенности

- Полноэкранный режим
- Альбомная ориентация
- Адаптивный размер под разные экраны
- Подготовлена структура для спрайтов (заглушки используются сейчас)
- Интеграция с Yandex Mobile Ads для показа рекламы

## Безопасность

⚠️ **Важно для open source:** Все секретные данные (пароли, ключи, Ad Unit ID) вынесены в конфигурационные файлы, которые исключены из репозитория через `.gitignore`:

- `android/key.properties` - пароли keystore (используйте `key.properties.example` как шаблон)
- `android/keystore.jks` - файл ключей подписи
- `android/local.properties` - локальные пути SDK
- `lib/utils/config.dart` - содержит Ad Unit ID (замените на свой для production)

## Игровые уровни

Игра разделена на два уровня:

1. **Уровень 1: Перепрыгивание препятствий**
   - Игрок перепрыгивает препятствия
   - Собирает звезды
   - Фон и объекты двигаются влево
   - При сборе нужного количества звезд → переход к уровню 2

2. **Уровень 2: Бой с боссом**
   - Движение фона остановлено
   - Игрок в центре экрана
   - Босс бегает и атакует
   - Отображаются полоски здоровья

## Будущие улучшения

- Добавление спрайтов вместо геометрических фигур
- Реализация звуков и музыки
- Система эффектов частиц
- Полноценные экраны победы/поражения
- Сохранение прогресса
- Система достижений

## Лицензия

Этот проект распространяется под лицензией MIT. Подробности см. в файле [LICENSE](LICENSE).

## Вклад в проект

Приветствуются любые вклады! Если вы хотите внести свой вклад:

1. Форкните репозиторий
2. Создайте ветку для вашей функции (`git checkout -b feature/AmazingFeature`)
3. Закоммитьте изменения (`git commit -m 'Add some AmazingFeature'`)
4. Запушьте в ветку (`git push origin feature/AmazingFeature`)
5. Откройте Pull Request

## Автор

britov

## Благодарности

- [Flame](https://flame-engine.org/) - игровой движок для Flutter
- [Yandex Mobile Ads](https://yandex.ru/dev/mobile-ads/) - SDK для показа рекламы
