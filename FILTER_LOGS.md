# Как убрать логи MESA из консоли

Логи MESA - это системные логи Android от графического драйвера. Их нельзя убрать из кода, но можно отфильтровать.

## Способ 1: Использовать скрипт run_filtered.sh

```bash
cd zahvati_mena_mobile
./run_filtered.sh
```

## Способ 2: Использовать adb logcat с фильтрами

Если запускаете через IDE, откройте отдельный терминал и выполните:

```bash
# Очистить старые логи
adb logcat -c

# Показать только логи Flutter/Dart, исключая MESA
adb logcat | grep -v "I/MESA"
```

Или более точный фильтр:

```bash
adb logcat | grep -v -E "I/MESA|exportSyncFdForQSRILocked"
```

## Способ 3: Настроить фильтры в VS Code

Если используете VS Code, можно настроить фильтры в настройках терминала или использовать расширение для фильтрации логов.

## Способ 4: Использовать adb logcat с тегами

```bash
# Показать только нужные теги, исключая MESA
adb logcat -s flutter:D dart:D *:E | grep -v "I/MESA"
```

Это покажет только логи Flutter/Dart уровня Debug и все ошибки, исключая логи MESA.


