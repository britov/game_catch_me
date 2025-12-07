/// Константы игры
class GameConstants {
  // Физика игрока
  static const double gravity = 1200.0; // пикселей в секунду²
  static const double jumpPower = -850.0; // скорость прыжка (отрицательная = вверх) - позволяет прыгнуть выше экрана
  
  // Размеры игрока
  static const double playerWidth = 64.0;
  static const double playerHeight = 64.0;
  static const double playerStartX = 100.0;
  
  // Размеры препятствий
  static const double obstacleMinHeight = 64.0;
  static const double obstacleMaxHeight = 300.0; // Половина максимальной высоты прыжка
  static const double obstacleWidth = 64.0;
  static const double obstacleSpacing = 400.0;
  
  // Размеры звездочек
  static const double starSize = 32.0;
  static const double starSpacing = 300.0;
  static const double starCollectionPadding = 20.0; // Увеличенная зона сбора
  
  // Размеры босса
  static const double bossWidth = 128.0;
  static const double bossHeight = 128.0;
  static const int bossMaxHealth = 10;
  
  // Камера
  static const double cameraSpeed = 200.0; // пикселей в секунду
  
  // Игровые параметры
  static const int requiredStars = 10;
  static const int playerMaxHealth = 10;
  static const double groundHeight = 50.0; // Высота земли от низа экрана (минимум)
  
  // Звездочки - высота над землей (от 80 до 140 пикселей)
  static const StarHeightRange starHeightAboveGround = StarHeightRange(80.0, 140.0);
  
  // Ссылки
  static const String rustoreUrl = 'https://www.rustore.ru/catalog/app/com.britov.games.catchme';
}

/// Диапазон высоты звездочек над землей
class StarHeightRange {
  final double min;
  final double max;
  
  const StarHeightRange(this.min, this.max);
}

