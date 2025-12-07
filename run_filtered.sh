#!/bin/bash

# Скрипт для запуска Flutter приложения с фильтрацией логов MESA
# Использование: ./run_filtered.sh

cd "$(dirname "$0")"

# Запускаем Flutter и фильтруем логи MESA
flutter run 2>&1 | grep -v "I/MESA"


