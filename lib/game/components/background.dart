import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flame/components.dart';

/// Компонент фона (градиент неба)
class Background extends PositionComponent {
  Background({
    required Vector2 position,
    required Vector2 size,
  }) : super(
          position: position,
          size: size,
          priority: -10, // Низкий priority, чтобы отрисовывался первым (фон)
        );

  @override
  void render(Canvas canvas) {
    // Градиент неба
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF87CEEB),
        const Color(0xFF98FB98),
      ],
    );
    
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawRect(rect, paint);
  }
}

