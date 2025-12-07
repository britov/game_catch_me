import 'package:shared_preferences/shared_preferences.dart';

/// Менеджер сохранений
class SaveManager {
  static const String _storageKey = 'zahvatiMena_save';
  static const String _bestScoreKey = '${_storageKey}_bestScore';

  /// Сохранить лучший счет
  Future<void> saveBestScore(int score) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_bestScoreKey, score);
    } catch (e) {
      // Игнорируем ошибки
    }
  }

  /// Загрузить лучший счет
  Future<int> loadBestScore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_bestScoreKey) ?? 0;
    } catch (e) {
      return 0;
    }
  }

  /// Разблокировать достижение
  Future<void> unlockAchievement(String achievementId) async {
    // Заглушка для будущей реализации
  }

  /// Проверить, разблокировано ли достижение
  Future<bool> isAchievementUnlocked(String achievementId) async {
    // Заглушка для будущей реализации
    return false;
  }

  /// Очистить все сохранения
  Future<void> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_bestScoreKey);
    } catch (e) {
      // Игнорируем ошибки
    }
  }
}



