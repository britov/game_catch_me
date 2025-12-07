import 'dart:math' as math;
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import '../components/obstacle.dart';
import '../components/star.dart';
import '../../utils/constants.dart';
import 'game_level.dart';
import 'level_context.dart';

/// Уровень с препятствиями и звездами
/// Управляет движением объектов, генерацией, коллизиями и сбором звезд
class ObstacleLevel extends GameLevel {
  // Объекты уровня
  final List<Obstacle> obstacles = [];
  final List<Star> stars = [];
  
  // Генерация объектов
  double lastObstacleX = 100.0;
  double lastStarX = 100.0;
  
  // Счетчик собранных звезд
  int starsCollected = 0;

  ObstacleLevel(LevelContext context) : super(context);

  @override
  void onEnter() {
    print('[OBSTACLE_LEVEL] Вход в уровень препятствий');
    
    // Сбрасываем счетчик звезд
    starsCollected = 0;
    context.uiManager.setStarsCount(0);
    
    // Сбрасываем позиции генерации
    lastObstacleX = GameConstants.playerStartX + 200.0;
    lastStarX = GameConstants.playerStartX + 150.0;
    
    // Генерируем начальные объекты
    generateInitialObjects();
  }

  @override
  void onExit() {
    print('[OBSTACLE_LEVEL] Выход из уровня препятствий');
    
    // Очищаем все объекты
    for (final obstacle in obstacles) {
      context.game.remove(obstacle);
    }
    obstacles.clear();
    
    for (final star in stars) {
      context.game.remove(star);
    }
    stars.clear();
  }

  @override
  void update(double dt) {
    // Проверяем, что размеры игры установлены
    if (context.game.size.x <= 0 || context.game.size.y <= 0) {
      return; // Пропускаем обновление, если размеры еще не установлены
    }
    
    // Если объекты еще не сгенерированы, пытаемся сгенерировать их
    if (obstacles.isEmpty && stars.isEmpty) {
      generateInitialObjects();
    }
    
    // Двигаем фон и землю влево
    final speed = context.worldSpeed * dt;
    if (context.background != null) {
      context.background!.position.x -= speed;
    }
    if (context.backgroundDecorations != null) {
      context.backgroundDecorations!.position.x -= speed;
    }
    if (context.ground != null) {
      context.ground!.position.x -= speed;
    }
    
    // Рекламные баннеры теперь фиксированы внизу экрана через overlay
    // и не двигаются вместе с миром
    
    // Двигаем препятствия влево
    for (final obstacle in obstacles) {
      obstacle.position.x -= speed;
    }
    
    // Двигаем звезды влево
    for (final star in stars) {
      star.position.x -= speed;
    }
    
    // Видимая область: от 0 до size.x (камера не двигается)
    final visibleLeft = 0.0;
    final visibleRight = context.game.size.x;
    
    // Обновление препятствий
    // Удаляем препятствия, которые ушли далеко за левый край экрана
    obstacles.removeWhere((obstacle) {
      final obstacleRight = obstacle.position.x + obstacle.size.x;
      if (obstacleRight < visibleLeft - 100) {
        context.game.remove(obstacle);
        return true;
      }
      return false;
    });
    
    // Обновление звездочек
    // Удаляем звезды, которые ушли далеко за левый край экрана или были собраны
    stars.removeWhere((star) {
      if (star.collected) {
        return true;
      }
      final starRight = star.position.x + star.size.x;
      if (starRight < visibleLeft - 100) {
        context.game.remove(star);
        return true;
      }
      return false;
    });
    
    // Генерация новых объектов
    // Генерируем объекты справа от видимой области
    while (lastObstacleX < visibleRight + 1000) {
      generateObstacle();
    }
    while (lastStarX < visibleRight + 1000) {
      generateStar();
    }
    
    // Проверка коллизий с препятствиями
    final playerWorldX = context.player.position.x;
    final playerWorldBounds = Rect.fromLTWH(
      playerWorldX,
      context.player.position.y,
      context.player.size.x,
      context.player.size.y,
    );
    
    for (final obstacle in obstacles) {
      // Более точная проверка коллизии с небольшим запасом
      final playerRight = playerWorldX + context.player.size.x;
      final playerLeft = playerWorldX;
      final playerTop = context.player.position.y;
      final playerBottom = context.player.position.y + context.player.size.y;
      
      final obstacleRight = obstacle.position.x + obstacle.size.x;
      final obstacleLeft = obstacle.position.x;
      final obstacleTop = obstacle.position.y;
      final obstacleBottom = obstacle.position.y + obstacle.size.y;
      
      // Проверяем пересечение по обеим осям с небольшим запасом (5 пикселей)
      const padding = 5.0;
      final horizontalOverlap = (playerLeft + padding) < obstacleRight && (playerRight - padding) > obstacleLeft;
      final verticalOverlap = (playerTop + padding) < obstacleBottom && (playerBottom - padding) > obstacleTop;
      
      if (horizontalOverlap && verticalOverlap) {
        print('[OBSTACLE_LEVEL] КОЛЛИЗИЯ с препятствием!');
        context.soundManager.playObstacleHit();
        (context.game as dynamic).gameOver();
        return;
      }
    }
    
    // Проверка сбора звездочек
    for (final star in stars) {
      if (!star.collected && star.active) {
        final starBounds = Rect.fromLTWH(
          star.position.x - GameConstants.starCollectionPadding,
          star.position.y - GameConstants.starCollectionPadding,
          star.size.x + GameConstants.starCollectionPadding * 2,
          star.size.y + GameConstants.starCollectionPadding * 2,
        );
        
        if (playerWorldBounds.overlaps(starBounds)) {
          if (star.collect()) {
            starsCollected++;
            context.uiManager.setStarsCount(starsCollected);
            context.soundManager.playStarCollect();
            context.particleManager.createStarCollectEffect(star.position.x, star.position.y);
            
            context.game.remove(star);
            
            // Проверка на достижение нужного количества звездочек
            print('[OBSTACLE_LEVEL] Звезда собрана! starsCollected: $starsCollected, requiredStars: ${GameConstants.requiredStars}');
            if (starsCollected >= GameConstants.requiredStars) {
              print('[OBSTACLE_LEVEL] Достаточно звезд! Переходим к боссу');
              (context.game as dynamic).switchToBossLevel();
              return;
            }
          }
        }
      }
    }
  }

  @override
  bool onTap(TapDownEvent event) {
    // Обычная игра: прыжок
    print('[OBSTACLE_LEVEL] onTapDown, вызываем player.jump()');
    context.player.jump();
    context.soundManager.playJump();
    return true;
  }

  /// Сгенерировать начальные объекты
  void generateInitialObjects() {
    print('[OBSTACLE_LEVEL] generateInitialObjects() вызван, size=${context.game.size.x}x${context.game.size.y}, groundLevel=${context.groundLevel}');
    
    // Проверяем, что размеры игры установлены
    if (context.game.size.x <= 0 || context.game.size.y <= 0) {
      print('[OBSTACLE_LEVEL] Предупреждение: размеры игры еще не установлены, откладываем генерацию');
      return;
    }
    
    // Генерируем достаточно объектов вперед
    for (int i = 0; i < 30; i++) {
      generateObstacle();
      generateStar();
    }
    
    print('[OBSTACLE_LEVEL] Сгенерировано объектов: препятствий: ${obstacles.length}, звезд: ${stars.length}');
  }

  /// Сгенерировать препятствие
  void generateObstacle() {
    // Проверяем, что размеры игры установлены
    if (context.game.size.x <= 0 || context.game.size.y <= 0) {
      print('[OBSTACLE_LEVEL] Предупреждение: размеры игры еще не установлены, пропускаем генерацию препятствия');
      return;
    }
    
    // Для первых объектов используем минимальный интервал
    double spacing;
    if (lastObstacleX < GameConstants.playerStartX + 300) {
      spacing = 250.0;
    } else if (lastObstacleX < GameConstants.playerStartX + 800) {
      spacing = 300.0;
    } else {
      spacing = GameConstants.obstacleSpacing;
    }
    final x = lastObstacleX + spacing + math.Random().nextDouble() * 100;
    // Максимальная высота препятствия - не больше трети экрана
    final maxObstacleHeight = context.game.size.y / 3.0;
    final height = math.min(
      GameConstants.obstacleMinHeight +
          math.Random().nextDouble() *
              (maxObstacleHeight - GameConstants.obstacleMinHeight),
      maxObstacleHeight,
    );
    final y = context.groundLevel - height;
    
    final obstacle = Obstacle(
      position: Vector2(x, y),
      size: Vector2(GameConstants.obstacleWidth, height),
    );
    
    obstacles.add(obstacle);
    context.game.add(obstacle);
    lastObstacleX = x;
    
    print('[OBSTACLE_LEVEL] Создано препятствие: x=$x, y=$y, height=$height, groundLevel=${context.groundLevel}');
  }

  /// Проверить, доступна ли позиция для звездочки (не пересекается с препятствиями)
  bool _isStarPositionValid(Vector2 starPosition) {
    // Используем те же границы, что и при сборе звездочек (с учетом padding)
    final starBounds = Rect.fromLTWH(
      starPosition.x - GameConstants.starCollectionPadding,
      starPosition.y - GameConstants.starCollectionPadding,
      GameConstants.starSize + GameConstants.starCollectionPadding * 2,
      GameConstants.starSize + GameConstants.starCollectionPadding * 2,
    );
    
    // Проверяем пересечение со всеми препятствиями
    for (final obstacle in obstacles) {
      final obstacleBounds = Rect.fromLTWH(
        obstacle.position.x,
        obstacle.position.y,
        obstacle.size.x,
        obstacle.size.y,
      );
      
      if (starBounds.overlaps(obstacleBounds)) {
        return false;
      }
    }
    
    return true;
  }

  /// Сгенерировать звездочку
  void generateStar() {
    // Проверяем, что размеры игры установлены
    if (context.game.size.x <= 0 || context.game.size.y <= 0) {
      print('[OBSTACLE_LEVEL] Предупреждение: размеры игры еще не установлены, пропускаем генерацию звезды');
      return;
    }
    
    // Для первых объектов используем минимальный интервал
    double spacing;
    if (lastStarX < GameConstants.playerStartX + 250) {
      spacing = 150.0;
    } else if (lastStarX < GameConstants.playerStartX + 600) {
      spacing = 200.0;
    } else {
      spacing = GameConstants.starSpacing;
    }
    
    final baseX = lastStarX + spacing;
    const maxAttempts = 10;
    
    // Пытаемся найти валидную позицию
    for (int attempt = 0; attempt < maxAttempts; attempt++) {
      // Варьируем X координату и высоту в допустимых пределах
      final x = baseX + math.Random().nextDouble() * 100;
      final heightAboveGround = GameConstants.starHeightAboveGround.min +
          math.Random().nextDouble() *
              (GameConstants.starHeightAboveGround.max -
                  GameConstants.starHeightAboveGround.min);
      final y = context.groundLevel - heightAboveGround;
      
      final starPosition = Vector2(x, y);
      
      // Проверяем, доступна ли позиция
      if (_isStarPositionValid(starPosition)) {
        final star = Star(position: starPosition);
        stars.add(star);
        context.game.add(star);
        lastStarX = x;
        
        print('[OBSTACLE_LEVEL] Создана звезда: x=$x, y=$y');
        return; // Успешно создали звездочку
      }
    }
    
    // Если не удалось найти валидную позицию после всех попыток,
    // обновляем lastStarX, чтобы не зацикливаться
    lastStarX = baseX + 100;
    print('[OBSTACLE_LEVEL] Не удалось найти валидную позицию для звезды после $maxAttempts попыток, пропускаем');
  }
}

