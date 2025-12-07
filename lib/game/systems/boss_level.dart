import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import '../components/boss.dart';
import '../../utils/constants.dart';
import 'game_level.dart';
import 'level_context.dart';

/// Уровень с боссом
/// Управляет боссом, коллизиями и обработкой тапов
class BossLevel extends GameLevel {
  Boss? boss;

  BossLevel(LevelContext context) : super(context);

  @override
  void onEnter() {
    print('[BOSS_LEVEL] Вход в уровень босса');
    
    // Перемещаем игрока в центр экрана
    final playerCenterX = context.game.size.x / 2 - GameConstants.playerWidth / 2;
    context.player.position.x = playerCenterX;
    print('[BOSS_LEVEL] Игрок перемещен в центр экрана: x=$playerCenterX');
    
    // Босс появляется справа от экрана на земле
    final bossX = context.game.size.x - 200;
    final bossY = context.groundLevel - GameConstants.bossHeight;
    boss = Boss(position: Vector2(bossX, bossY));
    boss!.activate();
    boss!.setScreenParams(context.game.size.x, context.player.position.x);
    context.game.add(boss!);
    
    context.uiManager.setBossHealth(boss!.getHealth(), boss!.getMaxHealth());
    context.uiManager.setPlayerHealth(context.player.getHealth(), context.player.getMaxHealth());
  }

  @override
  void onExit() {
    print('[BOSS_LEVEL] Выход из уровня босса');
    
    // Удаляем босса
    if (boss != null) {
      if (boss!.isActive()) {
        boss!.deactivate();
      }
      try {
        context.game.remove(boss!);
      } catch (e) {
        print('[BOSS_LEVEL] Ошибка при удалении босса: $e');
      }
      boss = null;
    }
    
    context.uiManager.hideBossHealth();
  }

  @override
  void update(double dt) {
    // Дополнительная проверка: если босс был удален, но уровень еще активен
    if (boss == null) {
      print('[BOSS_LEVEL] Обнаружено несоответствие: boss == null. Переключаемся на уровень препятствий');
      (context.game as dynamic).switchToObstacleLevel();
      return;
    }
    
    // Дополнительная проверка: если босс не активен
    if (!boss!.isActive()) {
      print('[BOSS_LEVEL] Обнаружено несоответствие: boss не активен. Переключаемся на уровень препятствий');
      (context.game as dynamic).switchToObstacleLevel();
      return;
    }
    
    // Обновляем параметры босса
    boss!.setScreenParams(context.game.size.x, context.player.position.x);
    
    // В режиме босса движение останавливается - это отдельная карта
    // Фон и земля не двигаются
    // Босс двигается сам через свой update метод
    
    // Проверка коллизии босса с игроком
    final playerBounds = Rect.fromLTWH(
      context.player.position.x,
      context.player.position.y,
      context.player.size.x,
      context.player.size.y,
    );
    
    final bossBounds = Rect.fromLTWH(
      boss!.position.x,
      boss!.position.y,
      boss!.size.x,
      boss!.size.y,
    );
    
    if (playerBounds.overlaps(bossBounds)) {
      final playerDied = context.player.takeDamage();
      context.soundManager.playPlayerHurt();
      context.uiManager.setPlayerHealth(context.player.getHealth(), context.player.getMaxHealth());
      
      if (playerDied) {
        (context.game as dynamic).gameOver();
        return;
      }
    }
  }

  @override
  bool onTap(TapDownEvent event) {
    if (boss == null || !boss!.isActive()) {
      return false;
    }
    
    // Бой с боссом: тап по боссу наносит урон
    final worldPos = event.localPosition;
    final bossBounds = Rect.fromLTWH(
      boss!.position.x,
      boss!.position.y,
      boss!.size.x,
      boss!.size.y,
    );
    
    if (bossBounds.contains(Offset(worldPos.x, worldPos.y))) {
      final defeated = boss!.takeDamage();
      context.soundManager.playBossHit();
      
      context.uiManager.setBossHealth(boss!.getHealth(), boss!.getMaxHealth());
      
      if (defeated) {
        (context.game as dynamic).showVictory();
        return true;
      }
    }
    
    return false;
  }
}

