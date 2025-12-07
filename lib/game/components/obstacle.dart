import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';

/// Компонент препятствия
class Obstacle extends PositionComponent with HasCollisionDetection {
  bool active = true;
  
  Obstacle({
    required Vector2 position,
    required Vector2 size,
  }) : super(
          position: position,
          size: size,
          priority: 0, // Приоритет выше земли (-5), чтобы препятствия были видны
        );

  @override
  Future<void> onLoad() async {
    print('[OBSTACLE] onLoad: position=(${position.x}, ${position.y}), size=(${size.x}, ${size.y})');
    // Добавляем хитбокс для коллизий
    add(RectangleHitbox());
  }

  // Препятствия статичны, но могут быть удалены если вышли за экран
  // (управляется в основном классе игры)

  @override
  void render(Canvas canvas) {
    // Заглушка: коричневый прямоугольник
    final paint = Paint()
      ..color = const Color(0xFF8B4513)
      ..style = PaintingStyle.fill;
    
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), paint);
    
    // Текстура для реалистичности
    final texturePaint = Paint()
      ..color = const Color(0xFF654321)
      ..style = PaintingStyle.fill;
    
    canvas.drawRect(
      Rect.fromLTWH(5, 5, size.x - 10, size.y - 10),
      texturePaint,
    );
  }
}

