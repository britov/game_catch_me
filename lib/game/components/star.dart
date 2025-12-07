import 'dart:ui';
import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import '../../utils/constants.dart';

/// Компонент звездочки для сбора
class Star extends PositionComponent with HasCollisionDetection {
  bool active = true;
  bool collected = false;
  double rotation = 0.0;
  final double rotationSpeed = 180.0; // градусов в секунду
  
  Star({required Vector2 position})
      : super(
          position: position,
          size: Vector2.all(GameConstants.starSize),
          priority: 0, // Приоритет выше земли (-5), чтобы звезды были видны
        );

  @override
  Future<void> onLoad() async {
    print('[STAR] onLoad: position=(${position.x}, ${position.y}), size=(${size.x}, ${size.y})');
    // Добавляем хитбокс с увеличенной зоной сбора
    final hitboxSize = GameConstants.starSize + GameConstants.starCollectionPadding * 2;
    add(RectangleHitbox(
      size: Vector2.all(hitboxSize),
      position: Vector2(
        -GameConstants.starCollectionPadding,
        -GameConstants.starCollectionPadding,
      ),
    ));
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (collected) {
      active = false;
      return;
    }

    // Вращение звездочки
    rotation += rotationSpeed * dt;
    if (rotation >= 360) {
      rotation -= 360;
    }
  }

  @override
  void render(Canvas canvas) {
    if (collected) {
      return;
    }

    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    canvas.rotate(rotation * math.pi / 180);

    // Заглушка: желтая звезда
    _drawStar(canvas, 0, 0, size.x / 2, size.x / 4, 5);

    canvas.restore();
  }

  /// Нарисовать звезду
  void _drawStar(Canvas canvas, double cx, double cy, double outerRadius,
      double innerRadius, int spikes) {
    final paint = Paint()
      ..color = const Color(0xFFFFD700)
      ..style = PaintingStyle.fill;
    
    final strokePaint = Paint()
      ..color = const Color(0xFFFFA500)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path();
    double rot = math.pi / 2 * 3;
    const step = math.pi / 5;

    path.moveTo(cx, cy - outerRadius);
    for (int i = 0; i < 5; i++) {
      double x = cx + math.cos(rot) * outerRadius;
      double y = cy + math.sin(rot) * outerRadius;
      path.lineTo(x, y);
      rot += step;

      x = cx + math.cos(rot) * innerRadius;
      y = cy + math.sin(rot) * innerRadius;
      path.lineTo(x, y);
      rot += step;
    }
    path.lineTo(cx, cy - outerRadius);
    path.close();

    canvas.drawPath(path, paint);
    canvas.drawPath(path, strokePaint);
  }

  /// Собрать звездочку
  bool collect() {
    if (!collected) {
      collected = true;
      active = false;
      return true;
    }
    return false;
  }
}

