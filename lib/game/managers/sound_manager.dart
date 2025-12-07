import 'package:flame_audio/flame_audio.dart';

/// Менеджер звуков
class SoundManager {
  bool musicEnabled = true;
  bool soundEnabled = true;
  
  bool _soundsInitialized = false;
  bool _backgroundMusicPlaying = false;

  /// Инициализация звуков (предзагрузка)
  Future<void> initializeSounds() async {
    if (_soundsInitialized) {
      return;
    }
    
    try {
      // Инициализируем BGM для фоновой музыки
      FlameAudio.bgm.initialize();
      
      // Предзагружаем все звуковые эффекты
      await FlameAudio.audioCache.loadAll([
        'jump.m4a',
        'star_collect.m4a',
        'boss_hit.m4a',
        'obstacle_hit.m4a',
        'player_hurt.m4a',
        'victory.m4a',
        'game_over.m4a',
        'boss_attack.m4a',
      ]);
      
      _soundsInitialized = true;
      print('[SOUND_MANAGER] Звуки успешно загружены');
    } catch (e) {
      print('[SOUND_MANAGER] Ошибка при загрузке звуков: $e');
      // Продолжаем работу даже если звуки не загрузились
      _soundsInitialized = true;
    }
  }

  /// Воспроизвести звук прыжка
  void playJump() {
    if (!soundEnabled) return;
    try {
      FlameAudio.play('jump.m4a');
    } catch (e) {
      print('[SOUND_MANAGER] Ошибка воспроизведения звука прыжка: $e');
    }
  }

  /// Воспроизвести звук сбора звездочки
  void playStarCollect() {
    if (!soundEnabled) return;
    try {
      FlameAudio.play('star_collect.m4a');
    } catch (e) {
      print('[SOUND_MANAGER] Ошибка воспроизведения звука сбора звезды: $e');
    }
  }

  /// Воспроизвести звук удара по боссу
  void playBossHit() {
    if (!soundEnabled) return;
    try {
      FlameAudio.play('boss_hit.m4a');
    } catch (e) {
      print('[SOUND_MANAGER] Ошибка воспроизведения звука удара по боссу: $e');
    }
  }

  /// Воспроизвести звук столкновения с препятствием
  void playObstacleHit() {
    if (!soundEnabled) return;
    try {
      FlameAudio.play('obstacle_hit.m4a');
    } catch (e) {
      print('[SOUND_MANAGER] Ошибка воспроизведения звука столкновения: $e');
    }
  }

  /// Воспроизвести звук получения урона игроком
  void playPlayerHurt() {
    if (!soundEnabled) return;
    try {
      FlameAudio.play('player_hurt.m4a');
    } catch (e) {
      print('[SOUND_MANAGER] Ошибка воспроизведения звука получения урона: $e');
    }
  }

  /// Воспроизвести звук победы
  void playVictory() {
    if (!soundEnabled) return;
    try {
      FlameAudio.play('victory.m4a');
    } catch (e) {
      print('[SOUND_MANAGER] Ошибка воспроизведения звука победы: $e');
    }
  }

  /// Воспроизвести звук поражения
  void playGameOver() {
    if (!soundEnabled) return;
    try {
      FlameAudio.play('game_over.m4a');
    } catch (e) {
      print('[SOUND_MANAGER] Ошибка воспроизведения звука поражения: $e');
    }
  }

  /// Воспроизвести звук атаки босса
  void playBossAttack() {
    if (!soundEnabled) return;
    try {
      FlameAudio.play('boss_attack.m4a');
    } catch (e) {
      print('[SOUND_MANAGER] Ошибка воспроизведения звука атаки босса: $e');
    }
  }

  /// Воспроизвести фоновую музыку
  void playBackgroundMusic() {
    if (!musicEnabled || _backgroundMusicPlaying) return;
    try {
      FlameAudio.bgm.play('background_music.m4a');
      _backgroundMusicPlaying = true;
    } catch (e) {
      print('[SOUND_MANAGER] Ошибка воспроизведения фоновой музыки: $e');
    }
  }

  /// Остановить фоновую музыку
  void stopBackgroundMusic() {
    if (!_backgroundMusicPlaying) return;
    try {
      FlameAudio.bgm.stop();
      _backgroundMusicPlaying = false;
    } catch (e) {
      print('[SOUND_MANAGER] Ошибка остановки фоновой музыки: $e');
    }
  }

  /// Включить/выключить звуки
  void setSoundEnabled(bool enabled) {
    soundEnabled = enabled;
    if (!enabled) {
      // Останавливаем все звуковые эффекты при выключении
      // (фоновую музыку не трогаем, она управляется отдельно)
    }
  }

  /// Включить/выключить музыку
  void setMusicEnabled(bool enabled) {
    musicEnabled = enabled;
    if (!enabled) {
      stopBackgroundMusic();
    } else if (!_backgroundMusicPlaying) {
      playBackgroundMusic();
    }
  }
}



