import 'package:flame/events.dart';
import 'level_context.dart';

/// Базовый абстрактный класс для уровней игры
/// Использует State Pattern для разделения логики разных уровней
abstract class GameLevel {
  final LevelContext context;

  GameLevel(this.context);

  /// Вызывается при входе в уровень
  /// Здесь инициализируются объекты уровня
  void onEnter();

  /// Вызывается при выходе из уровня
  /// Здесь очищаются ресурсы уровня
  void onExit();

  /// Обновление логики уровня
  /// Вызывается каждый кадр
  void update(double dt);

  /// Обработка тапа/клика
  /// Возвращает true, если событие обработано
  bool onTap(TapDownEvent event);
}


