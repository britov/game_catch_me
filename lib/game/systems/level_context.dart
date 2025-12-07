import 'package:flame/game.dart';
import '../components/player.dart';
import '../components/background.dart';
import '../components/ground.dart';
import '../components/background_decorations.dart';
import '../managers/ui_manager.dart';
import '../managers/sound_manager.dart';
import '../managers/particle_manager.dart';

/// Контекст с общими ресурсами для уровней игры
/// Избегает циклических зависимостей между уровнями и основным классом игры
class LevelContext {
  final FlameGame game;
  final Player player;
  final Background? background;
  final BackgroundDecorations? backgroundDecorations;
  final Ground? ground;
  final UIManager uiManager;
  final SoundManager soundManager;
  final ParticleManager particleManager;
  final double groundLevel;
  final double worldSpeed;

  LevelContext({
    required this.game,
    required this.player,
    required this.background,
    required this.backgroundDecorations,
    required this.ground,
    required this.uiManager,
    required this.soundManager,
    required this.particleManager,
    required this.groundLevel,
    required this.worldSpeed,
  });
}

