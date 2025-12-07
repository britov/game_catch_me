import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import '../../utils/constants.dart';

/// Компонент игрока
class Player extends PositionComponent with HasCollisionDetection, CollisionCallbacks {
  double velocityY = 0.0;
  double groundY = 0.0;
  bool isJumping = false;
  bool isOnGround = true;
  int health = GameConstants.playerMaxHealth;
  int maxHealth = GameConstants.playerMaxHealth;
  double hurtTimer = 0.0;
  final double hurtDuration = 0.3; // секунды для эффекта получения урона
  
  Player({required Vector2 position, required double groundLevel})
      : super(
          position: position,
          size: Vector2(GameConstants.playerWidth, GameConstants.playerHeight),
          priority: 1, // Приоритет выше препятствий и звезд (0), чтобы игрок был виден поверх них
        ) {
    groundY = groundLevel;
  }

  @override
  Future<void> onLoad() async {
    // Добавляем хитбокс для коллизий
    add(RectangleHitbox());
    
    // Заглушка: синий прямоугольник
    // В будущем можно заменить на SpriteComponent
  }

  /// Нанести урон игроку
  bool takeDamage() {
    if (hurtTimer > 0) {
      return false; // Иммунитет после получения урона
    }
    
    health--;
    hurtTimer = hurtDuration;
    
    if (health <= 0) {
      return true; // Игрок погиб
    }
    
    return false;
  }

  /// Прыжок
  void jump() {
    print('[PLAYER] jump() вызван, isOnGround: $isOnGround, isJumping: $isJumping, position.y: ${position.y}, groundY: $groundY, velocityY: $velocityY');
    // Проверяем, действительно ли игрок на земле (с небольшой погрешностью)
    const epsilon = 1.0;
    final isReallyOnGround = (position.y >= groundY - epsilon) && velocityY.abs() < 10.0;
    
    if (isReallyOnGround || isOnGround) {
      velocityY = GameConstants.jumpPower;
      isJumping = true;
      isOnGround = false;
      print('[PLAYER] Прыжок выполнен! velocityY: $velocityY, isReallyOnGround: $isReallyOnGround');
    } else {
      print('[PLAYER] Прыжок НЕ выполнен - не на земле! position.y: ${position.y}, groundY: $groundY, diff: ${(position.y - groundY).abs()}');
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    // Обновление таймера получения урона
    if (hurtTimer > 0) {
      hurtTimer -= dt;
      if (hurtTimer < 0) {
        hurtTimer = 0;
      }
    }
    
    // Применяем гравитацию
    velocityY += GameConstants.gravity * dt;
    
    // Обновляем позицию
    position.y += velocityY * dt;
    
    // Проверка земли - улучшенная логика для повторных прыжков
    // Используем небольшую погрешность для точного определения приземления
    const epsilon = 0.1;
    if (position.y >= groundY - epsilon) {
      final wasOnGround = isOnGround;
      position.y = groundY;
      velocityY = 0.0;
      isJumping = false;
      isOnGround = true; // Убеждаемся, что это устанавливается сразу
      if (!wasOnGround) {
        print('[PLAYER] Приземлился! position.y: ${position.y}, groundY: $groundY, isOnGround: $isOnGround, velocityY: $velocityY');
      }
    } else if (position.y < groundY - epsilon) {
      // Игрок в воздухе - точно не на земле
      isOnGround = false;
      if (velocityY > 0) {
        // Игрок падает
        isJumping = false;
      }
    }
  }

  static int renderCount = 0;
  
  @override
  void render(Canvas canvas) {
    renderCount++;
    if (renderCount % 60 == 0) {
      print('[PLAYER] render вызван: position=(${position.x}, ${position.y}), size=(${size.x}, ${size.y})');
    }
    
    // Эффект получения урона (мигание)
    double alpha = 1.0;
    if (hurtTimer > 0) {
      alpha = 0.5 + (hurtTimer / hurtDuration) * 0.5;
    }
    
    // Заглушка: синий прямоугольник с закругленными углами
    final paint = Paint()
      ..color = const Color(0xFF4A90E2).withValues(alpha: alpha)
      ..style = PaintingStyle.fill;
    
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.x, size.y),
      const Radius.circular(8),
    );
    canvas.drawRRect(rect, paint);
    
    // Глаза для персонажа
    final eyePaint = Paint()..color = Colors.white;
    canvas.drawRect(const Rect.fromLTWH(15, 20, 8, 8), eyePaint);
    canvas.drawRect(const Rect.fromLTWH(41, 20, 8, 8), eyePaint);
  }

  /// Сбросить позицию игрока
  void reset() {
    position.y = groundY;
    velocityY = 0.0;
    isJumping = false;
    isOnGround = true;
  }

  int getHealth() => health;
  int getMaxHealth() => maxHealth;
}

