import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Компонент рекламного билборда на заднем фоне
/// Использует Yandex Mobile Ads для отображения рекламного баннера
/// 
/// ВАЖНО: Для полноценной работы рекламы необходимо использовать overlay
/// в GameWidget, так как рекламные виджеты не могут быть напрямую
/// интегрированы в Flame компоненты через Canvas.
/// 
/// Этот компонент служит как маркер позиции для размещения рекламы через overlay.
class AdBillboard extends PositionComponent {
  // Ad Unit ID для рекламного баннера
  // ВАЖНО: Замените на реальный Ad Unit ID из Рекламной сети Яндекса
  // Для тестирования можно использовать тестовый ID из документации
  final String adUnitId;
  
  // Амплитуда покачивания (в пикселях)
  final double swingAmplitude;
  
  // Период покачивания (в секундах)
  final double swingPeriod;
  
  // Время для анимации покачивания
  double _swingTime = 0.0;
  
  // Смещение от покачивания
  double _swingOffset = 0.0;
  
  // Видимость билборда
  bool _visible = true;
  
  AdBillboard({
    required Vector2 position,
    required Vector2 size,
    required this.adUnitId,
    this.swingAmplitude = 8.0, // Еле заметное покачивание
    this.swingPeriod = 5.0, // Период 5 секунд
  }) : super(
          position: position,
          size: size,
          priority: -5, // Между Background (-10) и Ground (0)
        );

  @override
  void update(double dt) {
    super.update(dt);
    
    // Обновляем анимацию покачивания
    _swingTime += dt;
    _swingOffset = math.sin((_swingTime / swingPeriod) * 2 * math.pi) * swingAmplitude;
  }

  @override
  void render(Canvas canvas) {
    if (!_visible) {
      return;
    }
    
    // Рисуем рамку билборда для визуальной интеграции
    // В реальной реализации реклама будет отображаться через overlay
    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      borderPaint,
    );
    
    // Полупрозрачный фон для обозначения места рекламы
    final bgPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;
    
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      bgPaint,
    );
  }

  /// Показать билборд
  void show() {
    _visible = true;
  }

  /// Скрыть билборд
  void hide() {
    _visible = false;
  }

  /// Получить текущее смещение от покачивания
  double get swingOffset => _swingOffset;
  
  /// Получить текущую позицию с учетом покачивания
  Vector2 get currentPosition => Vector2(
    position.x + _swingOffset,
    position.y,
  );
}

