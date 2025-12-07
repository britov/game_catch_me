import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flame/components.dart';

/// Декоративный кружочек на фоне
class _BackgroundCircle {
  final double x;
  final double y;
  final double radius;
  final Color color;
  final double opacity;

  _BackgroundCircle({
    required this.x,
    required this.y,
    required this.radius,
    required this.color,
    required this.opacity,
  });
}

/// Компонент декоративных элементов на фоне (кружочки)
class BackgroundDecorations extends PositionComponent {
  final List<_BackgroundCircle> circles = [];
  final double worldWidth;
  final double worldHeight;

  BackgroundDecorations({
    required Vector2 position,
    required Vector2 size,
    required this.worldWidth,
    required this.worldHeight,
  }) : super(
          position: position,
          size: size,
          priority: -9, // Чуть выше фона, но ниже других объектов
        );

  @override
  Future<void> onLoad() async {
    super.onLoad();
    _generateCircles();
    print('[BACKGROUND_DECORATIONS] Создано ${circles.length} кружочков');
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    // Компонент обновляется, движение происходит через изменение position.x извне
  }

  /// Генерировать кружочки по всему миру
  void _generateCircles() {
    final random = math.Random();
    // Генерируем больше кружочков для лучшей видимости движения
    final numCircles = (worldWidth / 150).round(); // Примерно один кружочек на каждые 150 пикселей
    
    for (int i = 0; i < numCircles; i++) {
      // Координаты относительно компонента (от 0 до worldWidth)
      final x = random.nextDouble() * worldWidth;
      final y = random.nextDouble() * worldHeight * 0.7; // Только в верхней части (небо)
      
      // Разные размеры кружочков - делаем их больше для лучшей видимости
      final radius = 12.0 + random.nextDouble() * 25.0; // От 12 до 37 пикселей
      
      // Разные цвета - светлые оттенки для неба, но более заметные
      final colorIndex = random.nextInt(5);
      Color color;
      switch (colorIndex) {
        case 0:
          color = const Color(0xFFFFFFFF); // Белый
          break;
        case 1:
          color = const Color(0xFFE0F7FA); // Светло-голубой
          break;
        case 2:
          color = const Color(0xFFB2EBF2); // Голубой
          break;
        case 3:
          color = const Color(0xFF81D4FA); // Более яркий голубой
          break;
        default:
          color = const Color(0xFFE8F5E9); // Светло-зеленый
      }
      
      // Разная прозрачность для эффекта глубины, но более заметная
      final opacity = 0.6 + random.nextDouble() * 0.3; // От 0.6 до 0.9
      
      circles.add(_BackgroundCircle(
        x: x,
        y: y,
        radius: radius,
        color: color,
        opacity: opacity,
      ));
    }
  }

  @override
  void render(Canvas canvas) {
    // В Flame canvas уже трансформирован относительно position компонента
    // Координаты кружочков хранятся относительно компонента (0 до worldWidth)
    // Когда компонент двигается (position.x меняется), кружочки автоматически двигаются вместе с ним
    
    for (final circle in circles) {
      // Рисуем заливку
      final fillPaint = Paint()
        ..color = circle.color.withValues(alpha: circle.opacity)
        ..style = PaintingStyle.fill;
      
      // Рисуем обводку для лучшей видимости
      final strokePaint = Paint()
        ..color = circle.color.withValues(alpha: circle.opacity * 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      
      // Рисуем кружочек - координаты уже относительно компонента
      canvas.drawCircle(
        Offset(circle.x, circle.y),
        circle.radius,
        fillPaint,
      );
      
      // Рисуем обводку
      canvas.drawCircle(
        Offset(circle.x, circle.y),
        circle.radius,
        strokePaint,
      );
    }
  }
}

