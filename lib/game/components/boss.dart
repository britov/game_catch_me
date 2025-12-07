import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import '../../utils/constants.dart';

/// Компонент финального босса
class Boss extends PositionComponent with HasCollisionDetection {
  bool active = false;
  int health = GameConstants.bossMaxHealth;
  int maxHealth = GameConstants.bossMaxHealth;
  double hurtTimer = 0.0;
  final double hurtDuration = 0.2; // секунды
  double velocityX = 0.0; // Скорость движения по X
  double attackTimer = 0.0; // Таймер до следующей атаки
  final double attackCooldown = 2.0; // Интервал между атаками (секунды)
  bool isAttacking = false; // Флаг атаки
  double attackSpeed = 300.0; // Скорость атаки
  double normalSpeed = 150.0; // Обычная скорость движения
  double screenWidth = 0.0; // Ширина экрана (устанавливается извне)
  double playerX = 0.0; // Позиция игрока по X (устанавливается извне)
  
  Boss({required Vector2 position})
      : super(
          position: position,
          size: Vector2(GameConstants.bossWidth, GameConstants.bossHeight),
        );

  @override
  Future<void> onLoad() async {
    // Добавляем хитбокс для коллизий и тапов
    add(RectangleHitbox());
  }

  /// Активировать босса
  void activate() {
    active = true;
    health = maxHealth;
  }

  /// Деактивировать босса
  void deactivate() {
    active = false;
  }

  /// Нанести урон боссу
  bool takeDamage() {
    if (!active) {
      return false;
    }

    health--;
    hurtTimer = hurtDuration;

    if (health <= 0) {
      active = false;
      return true; // Босс побежден
    }

    return false;
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (!active) {
      return;
    }

    // Обновление таймера получения урона
    if (hurtTimer > 0) {
      hurtTimer -= dt;
      if (hurtTimer < 0) {
        hurtTimer = 0;
      }
    }

    // Обновление таймера атаки
    if (attackTimer > 0) {
      attackTimer -= dt;
    } else if (!isAttacking) {
      // Начинаем атаку
      isAttacking = true;
      attackTimer = attackCooldown;
    }

    // Логика движения и атаки
    if (isAttacking) {
      // Атака: двигаемся к игроку
      final direction = (playerX - position.x).sign;
      velocityX = direction * attackSpeed;
      
      // Проверяем, достигли ли мы игрока (с небольшим запасом)
      final distanceToPlayer = (playerX - position.x).abs();
      if (distanceToPlayer < 50.0) {
        // Завершаем атаку и отходим
        isAttacking = false;
        attackTimer = attackCooldown;
        velocityX = -direction * normalSpeed; // Отходим в противоположную сторону
      }
    } else {
      // Обычное движение: бегаем по экрану
      if (position.x <= 0 || position.x + size.x >= screenWidth) {
        velocityX = -velocityX; // Меняем направление
      }
      if (velocityX == 0) {
        velocityX = normalSpeed; // Начинаем движение, если стоим
      }
    }

    // Обновляем позицию
    position.x += velocityX * dt;
    
    // Ограничиваем позицию границами экрана
    if (position.x < 0) {
      position.x = 0;
      velocityX = -velocityX;
    }
    if (position.x + size.x > screenWidth) {
      position.x = screenWidth - size.x;
      velocityX = -velocityX;
    }
  }

  @override
  void render(Canvas canvas) {
    if (!active) {
      return;
    }

    // Эффект получения урона (мигание)
    double alpha = 1.0;
    if (hurtTimer > 0) {
      alpha = 0.5 + math.sin((hurtTimer / hurtDuration) * math.pi * 10) * 0.5;
    }

    // Заглушка: большой фиолетовый/темный прямоугольник
    final paint = Paint()
      ..color = const Color(0xFF6A0DAD).withValues(alpha: alpha)
      ..style = PaintingStyle.fill;
    
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), paint);
    
    // Глаза босса
    final eyePaint = Paint()..color = const Color(0xFFFF0000);
    canvas.drawRect(const Rect.fromLTWH(30, 30, 20, 20), eyePaint);
    canvas.drawRect(const Rect.fromLTWH(78, 30, 20, 20), eyePaint);
    
    // Рот
    final mouthPaint = Paint()..color = Colors.black;
    canvas.drawRect(const Rect.fromLTWH(40, 70, 48, 20), mouthPaint);
  }

  /// Установить ширину экрана и позицию игрока
  void setScreenParams(double width, double playerXPos) {
    screenWidth = width;
    playerX = playerXPos;
  }

  int getHealth() => health;
  int getMaxHealth() => maxHealth;
  bool isActive() => active;
}

