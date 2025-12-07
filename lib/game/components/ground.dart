import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flame/components.dart';

/// Компонент земли
class Ground extends PositionComponent {
  Ground({
    required Vector2 position,
    required Vector2 size,
  }) : super(
          position: position,
          size: size,
          priority: -5, // Низкий priority, чтобы отрисовывался после фона, но перед игроком
        );

  @override
  void render(Canvas canvas) {
    // Земля - коричневый прямоугольник
    final groundPaint = Paint()..color = const Color(0xFF8B7355);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      groundPaint,
    );
  }
}

