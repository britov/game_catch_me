import 'dart:ui';
import 'dart:typed_data';
import 'dart:io';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:cross_file/cross_file.dart';
import 'components/player.dart';
import 'components/background.dart';
import 'components/ground.dart';
import 'components/background_decorations.dart';
import 'managers/ui_manager.dart';
import 'managers/sound_manager.dart';
import 'managers/particle_manager.dart';
import 'managers/save_manager.dart';
import 'systems/game_level.dart';
import 'systems/obstacle_level.dart';
import 'systems/boss_level.dart';
import 'systems/level_context.dart';
import '../utils/constants.dart';

/// Основной класс игры
class ZahvatiMenaGame extends FlameGame with HasCollisionDetection, TapCallbacks {
  // Игровое состояние (для UI и других проверок)
  String state = 'playing'; // 'playing', 'boss', 'victory', 'gameover'
  
  // Игрок
  late Player player;
  double groundLevel = 0.0;
  
  // Фон и земля
  Background? background;
  Ground? ground;
  BackgroundDecorations? backgroundDecorations;
  
  // Скорость движения сцены (фон и объекты двигаются влево)
  double worldSpeed = 0.0;
  
  // Менеджеры
  late UIManager uiManager;
  late SoundManager soundManager;
  late ParticleManager particleManager;
  late SaveManager saveManager;
  
  // Контекст для уровней
  late LevelContext levelContext;
  
  // Текущий активный уровень
  GameLevel? currentLevel;
  
  // Отслеживание времени игры
  double gameElapsedTime = 0.0;
  
  // Результаты игры (сохраняются при победе)
  int finalPlayerHealth = 0;
  double finalGameTime = 0.0;

  void _updateGroundLevel() {
    // Вычисляем уровень земли
    // В Flame size.x = ширина, size.y = высота всегда
    // В альбомном режиме size.x > size.y, но size.y всегда высота
    final screenHeight = size.y; // size.y всегда является высотой экрана
    groundLevel = screenHeight - GameConstants.groundHeight;
    
    // Обновляем размеры и позицию фона и земли, если они уже созданы
    if (background != null) {
      background!.size = Vector2(10000.0, size.y);
    }
    if (ground != null) {
      ground!.position.y = groundLevel;
      ground!.size = Vector2(10000.0, GameConstants.groundHeight);
    }
    
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Устанавливаем размер игры и камеру
    camera.viewfinder.visibleGameSize = size;
    camera.viewfinder.position = Vector2.zero();
    // Убеждаемся, что камера использует правильный anchor
    camera.viewfinder.anchor = Anchor.topLeft;
    
    // Вычисляем уровень земли
    _updateGroundLevel();
    
    // Создаем фон - очень широкий компонент, покрывающий весь игровой мир
    final backgroundWidth = 10000.0; // Достаточно широкий для игры
    background = Background(
      position: Vector2(0, 0),
      size: Vector2(backgroundWidth, size.y),
    );
    add(background!);
    
    // Создаем декоративные кружочки на фоне
    backgroundDecorations = BackgroundDecorations(
      position: Vector2(0, 0),
      size: Vector2(backgroundWidth, size.y),
      worldWidth: backgroundWidth,
      worldHeight: size.y,
    );
    add(backgroundDecorations!);
    
    // Рекламные баннеры теперь отображаются через overlay в GameWidget
    // (см. lib/main.dart) - они фиксированы внизу экрана и не двигаются с миром
    
    // Создаем землю - широкий компонент в мире
    final groundWidth = 10000.0; // Достаточно широкий для игры
    final groundY = groundLevel;
    ground = Ground(
      position: Vector2(0, groundY),
      size: Vector2(groundWidth, GameConstants.groundHeight),
    );
    add(ground!);
    
    // Создаем игрока на фиксированной позиции в мировых координатах
    // Игрок НЕ двигается по X - он остается на позиции GameConstants.playerStartX
    // Фон и объекты будут двигаться влево, создавая эффект движения
    final playerWorldX = GameConstants.playerStartX;
    final playerY = groundLevel - GameConstants.playerHeight;
    player = Player(
      position: Vector2(playerWorldX, playerY),
      groundLevel: playerY,
    );
    add(player);
    
    // Камера остается на месте (смотрит на начало координат)
    // Игрок будет виден на позиции GameConstants.playerStartX от левого края
    camera.viewfinder.position = Vector2.zero();
    camera.viewfinder.anchor = Anchor.topLeft;
    
    // Инициализируем скорость мира
    worldSpeed = GameConstants.cameraSpeed;
    
    // Создаем менеджеры
    uiManager = UIManager();
    add(uiManager);
    
    soundManager = SoundManager();
    // Инициализируем звуки асинхронно (не блокируем загрузку игры)
    soundManager.initializeSounds().then((_) {
      // Запускаем фоновую музыку после загрузки
      soundManager.playBackgroundMusic();
    }).catchError((e) {
      print('[GAME] Ошибка инициализации звуков: $e');
    });
    
    particleManager = ParticleManager();
    add(particleManager);
    
    saveManager = SaveManager();
    
    // Создаем контекст для уровней
    levelContext = LevelContext(
      game: this,
      player: player,
      background: background,
      backgroundDecorations: backgroundDecorations,
      ground: ground,
      uiManager: uiManager,
      soundManager: soundManager,
      particleManager: particleManager,
      groundLevel: groundLevel,
      worldSpeed: worldSpeed,
    );
    
    // Инициализируем время начала игры
    gameElapsedTime = 0.0;
    
    // Начинаем с уровня препятствий
    switchToObstacleLevel();
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    // Проверяем, что игра полностью загружена
    if (!hasLayout) {
      return;
    }
    
    // Обновляем время игры только во время активной игры
    if (state == 'playing' || state == 'boss') {
      gameElapsedTime += dt;
    }
    
    // Останавливаем игру если проиграли или выиграли
    if (state == 'gameover' || state == 'victory') {
      return; // Не обновляем игру в этих состояниях
    }
    
    // Делегируем обновление текущему уровню
    currentLevel?.update(dt);
  }

  static bool _firstRender = true;
  bool _playerPositionUpdated = false;
  
  @override
  void render(Canvas canvas) {
    if (_firstRender) {
      print('[GAME] Первый render: size=${size.x}x${size.y}, компонентов: ${children.length}');
      _firstRender = false;
      
      // Пересчитываем уровень земли и позицию игрока, когда размеры окончательно установлены
      if (!_playerPositionUpdated) {
        _updateGroundLevel();
        final playerY = groundLevel - GameConstants.playerHeight;
        // Игрок на фиксированной позиции в мире
        final playerWorldX = GameConstants.playerStartX;
        player.position.x = playerWorldX;
        player.position.y = playerY;
        player.groundY = playerY;
        _playerPositionUpdated = true;
        print('[GAME] Позиция игрока обновлена после render: position=($playerWorldX, $playerY), groundY=$playerY');
      }
    }
    
    // Фон и земля теперь компоненты, они будут отрисованы автоматически через super.render
    // Вызываем super.render для отрисовки всех компонентов (камера автоматически преобразует координаты)
    super.render(canvas);
  }

  @override
  bool onTapDown(TapDownEvent event) {
    if (state == 'victory') {
      // Проверяем, было ли нажатие на кнопки экрана победы
      final screenSize = size;
      const buttonWidth = 250.0;
      const buttonHeight = 60.0;
      const buttonSpacing = 20.0;
      final buttonX = (screenSize.x - buttonWidth) / 2;
      final shareButtonY = screenSize.y / 2 + 20.0;
      final restartButtonY = shareButtonY + buttonHeight + buttonSpacing;
      
      final tapOffset = Offset(event.localPosition.x, event.localPosition.y);
      
      // Кнопка "Поделиться"
      final shareButtonBounds = Rect.fromLTWH(buttonX, shareButtonY, buttonWidth, buttonHeight);
      if (shareButtonBounds.contains(tapOffset)) {
        shareScreenshot();
        return true;
      }
      
      // Кнопка "Начать снова"
      final restartButtonBounds = Rect.fromLTWH(buttonX, restartButtonY, buttonWidth, buttonHeight);
      if (restartButtonBounds.contains(tapOffset)) {
        restart();
        return true;
      }
      
      return true;
    }
    
    if (state == 'gameover') {
      // Проверяем, было ли нажатие на кнопку "Начать заново"
      final screenSize = size;
      final buttonWidth = 200.0;
      final buttonHeight = 60.0;
      final buttonX = (screenSize.x - buttonWidth) / 2;
      final buttonY = screenSize.y / 2 + 80.0;
      
      final buttonBounds = Rect.fromLTWH(buttonX, buttonY, buttonWidth, buttonHeight);
      // Преобразуем Vector2 в Offset для проверки нажатия
      final tapOffset = Offset(event.localPosition.x, event.localPosition.y);
      if (buttonBounds.contains(tapOffset)) {
        restart();
        return true;
      }
      return true;
    }
    
    // Делегируем обработку тапа текущему уровню
    if (currentLevel != null) {
      final handled = currentLevel!.onTap(event);
      if (handled) {
        return true;
      }
    }
    
    return true;
  }

  /// Переключиться на уровень препятствий
  void switchToObstacleLevel() {
    print('[GAME] Переключение на уровень препятствий');
    
    // Выходим из текущего уровня
    currentLevel?.onExit();
    
    // Обновляем контекст (на случай изменения groundLevel или worldSpeed)
    levelContext = LevelContext(
      game: this,
      player: player,
      background: background,
      backgroundDecorations: backgroundDecorations,
      ground: ground,
      uiManager: uiManager,
      soundManager: soundManager,
      particleManager: particleManager,
      groundLevel: groundLevel,
      worldSpeed: worldSpeed,
    );
    
    // Создаем и входим в новый уровень
    state = 'playing';
    currentLevel = ObstacleLevel(levelContext);
    currentLevel!.onEnter();
  }

  /// Переключиться на уровень босса
  void switchToBossLevel() {
    print('[GAME] Переключение на уровень босса');
    
    // Выходим из текущего уровня
    currentLevel?.onExit();
    
    // Обновляем контекст
    levelContext = LevelContext(
      game: this,
      player: player,
      background: background,
      backgroundDecorations: backgroundDecorations,
      ground: ground,
      uiManager: uiManager,
      soundManager: soundManager,
      particleManager: particleManager,
      groundLevel: groundLevel,
      worldSpeed: worldSpeed,
    );
    
    // Создаем и входим в новый уровень
    state = 'boss';
    currentLevel = BossLevel(levelContext);
    currentLevel!.onEnter();
  }

  /// Показать экран победы
  void showVictory() {
    print('[GAME] showVictory() вызван! Состояние меняется на victory');
    
    // Сохраняем результаты игры
    finalPlayerHealth = player.health;
    finalGameTime = gameElapsedTime;
    
    state = 'victory';
    soundManager.playVictory();
    uiManager.hideBossHealth();
    uiManager.setShowVictory();
  }

  /// Игра окончена
  void gameOver() {
    print('[GAME] gameOver() вызван! Состояние меняется на gameover');
    state = 'gameover';
    soundManager.playGameOver();
    uiManager.setShowGameOver();
  }

  /// Перезапустить игру
  void restart() {
    print('[GAME] restart() вызван, текущее состояние: $state');
    
    // СРАЗУ скрываем все UI элементы
    uiManager.setHideVictory();
    uiManager.hideBossHealth();
    uiManager.setPlayerHealth(0, 0);
    uiManager.setHideGameOver();
    
    // Выходим из текущего уровня (он сам очистит свои ресурсы)
    currentLevel?.onExit();
    currentLevel = null;
    
    // Сбрасываем позицию камеры
    camera.viewfinder.position = Vector2.zero();
    
    // Сбрасываем позиции фона и земли
    if (background != null) {
      background!.position.x = 0.0;
      background!.size = Vector2(10000.0, size.y);
    }
    if (backgroundDecorations != null) {
      backgroundDecorations!.position.x = 0.0;
    }
    if (ground != null) {
      _updateGroundLevel();
      ground!.position.x = 0.0;
      ground!.position.y = groundLevel;
      ground!.size = Vector2(10000.0, GameConstants.groundHeight);
    }
    
    // Сбрасываем игрока
    player.reset();
    player.health = player.maxHealth;
    player.hurtTimer = 0.0;
    
    // Обновляем позицию игрока
    _updateGroundLevel();
    final playerY = groundLevel - GameConstants.playerHeight;
    final playerWorldX = GameConstants.playerStartX;
    player.position.x = playerWorldX;
    player.position.y = playerY;
    player.groundY = playerY;
    
    // Сбрасываем время игры
    gameElapsedTime = 0.0;
    finalPlayerHealth = 0;
    finalGameTime = 0.0;
    
    // Перезапускаем фоновую музыку
    soundManager.stopBackgroundMusic();
    soundManager.playBackgroundMusic();
    
    // Переключаемся на уровень препятствий (он сам инициализируется)
    switchToObstacleLevel();
  }

  /// Форматировать время в строку ММ:СС
  String _formatTime(double seconds) {
    final duration = Duration(milliseconds: (seconds * 1000).round());
    final minutes = duration.inMinutes;
    final secs = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  /// Генерировать изображение с результатами игры
  Future<Uint8List> generateResultsImage() async {
    const imageWidth = 800.0;
    const imageHeight = 400.0;
    
    // Создаем PictureRecorder для рисования
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    
    // Рисуем фон с градиентом
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF1a1a2e),
        const Color(0xFF16213e),
        const Color(0xFF0f3460),
      ],
    );
    final backgroundRect = Rect.fromLTWH(0, 0, imageWidth, imageHeight);
    final backgroundPaint = Paint()..shader = gradient.createShader(backgroundRect);
    canvas.drawRect(backgroundRect, backgroundPaint);
    
    // Рисуем рамку
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawRect(backgroundRect, borderPaint);
    
    // Заголовок
    final titleStyle = TextStyle(
      color: Colors.white,
      fontSize: 48,
      fontWeight: FontWeight.bold,
      shadows: [
        Shadow(
          offset: const Offset(2, 2),
          blurRadius: 4,
          color: Colors.black.withValues(alpha: 0.5),
        ),
      ],
    );
    final titleSpan = TextSpan(
      text: 'Победа!',
      style: titleStyle,
    );
    final titlePainter = TextPainter(
      text: titleSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    titlePainter.layout();
    titlePainter.paint(
      canvas,
      Offset((imageWidth - titlePainter.width) / 2, 60),
    );
    
    // Время прохождения
    final timeText = 'Время прохождения: ${_formatTime(finalGameTime)}';
    final timeStyle = TextStyle(
      color: Colors.white,
      fontSize: 32,
      fontWeight: FontWeight.w600,
    );
    final timeSpan = TextSpan(
      text: timeText,
      style: timeStyle,
    );
    final timePainter = TextPainter(
      text: timeSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    timePainter.layout();
    timePainter.paint(
      canvas,
      Offset((imageWidth - timePainter.width) / 2, 180),
    );
    
    // Оставшиеся жизни
    final healthText = 'Оставшиеся жизни: $finalPlayerHealth/${player.maxHealth}';
    final healthStyle = TextStyle(
      color: Colors.white,
      fontSize: 32,
      fontWeight: FontWeight.w600,
    );
    final healthSpan = TextSpan(
      text: healthText,
      style: healthStyle,
    );
    final healthPainter = TextPainter(
      text: healthSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    healthPainter.layout();
    healthPainter.paint(
      canvas,
      Offset((imageWidth - healthPainter.width) / 2, 240),
    );
    
    // Декоративные элементы
    final starPaint = Paint()
      ..color = Colors.yellow.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(100, 100), 30, starPaint);
    canvas.drawCircle(const Offset(imageWidth - 100, 100), 30, starPaint);
    canvas.drawCircle(const Offset(100, imageHeight - 100), 30, starPaint);
    canvas.drawCircle(const Offset(imageWidth - 100, imageHeight - 100), 30, starPaint);
    
    // Конвертируем Picture в изображение
    final picture = recorder.endRecording();
    final image = await picture.toImage(imageWidth.toInt(), imageHeight.toInt());
    final byteData = await image.toByteData(format: ImageByteFormat.png);
    
    return byteData!.buffer.asUint8List();
  }

  /// Поделиться результатами игры
  Future<void> shareScreenshot() async {
    try {
      print('[GAME] Генерация изображения с результатами...');
      
      // Генерируем изображение
      final imageBytes = await generateResultsImage();
      
      // Сохраняем во временный файл
      final tempDir = await getTemporaryDirectory();
      final fileName = 'game_results_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(imageBytes);
      
      print('[GAME] Изображение сохранено: ${file.path}');
      
      // Проверяем, что файл существует
      if (!await file.exists()) {
        throw Exception('Файл не был создан: ${file.path}');
      }
      
      // Делимся файлом через XFile
      final xFile = XFile(
        file.path,
        mimeType: 'image/png',
        name: fileName,
      );
      
      final shareText = '''Я прошел игру "Захвати Меня"!
Время: ${_formatTime(finalGameTime)}
Жизни: $finalPlayerHealth/${player.maxHealth}

Попробуй побить мой результат в игре!
${GameConstants.rustoreUrl}''';
      
      final result = await Share.shareXFiles(
        [xFile],
        text: shareText,
        subject: 'Результаты игры "Захвати Меня"',
      );
      
      print('[GAME] Результаты успешно отправлены. Статус: ${result.status}');
    } on MissingPluginException catch (e) {
      print('[GAME] ОШИБКА: Плагин share_plus не зарегистрирован!');
      print('[GAME] Необходимо полностью пересобрать приложение:');
      print('[GAME] 1. Остановите приложение полностью');
      print('[GAME] 2. Выполните: flutter clean');
      print('[GAME] 3. Выполните: flutter pub get');
      print('[GAME] 4. Запустите: flutter run (НЕ hot reload!)');
      print('[GAME] Ошибка: $e');
      
      // Показываем пользователю информацию о сохраненном файле
      try {
        final tempDir = await getTemporaryDirectory();
        final fileName = 'game_results_${DateTime.now().millisecondsSinceEpoch}.png';
        final file = File('${tempDir.path}/$fileName');
        final imageBytes = await generateResultsImage();
        await file.writeAsBytes(imageBytes);
        print('[GAME] Изображение сохранено в: ${file.path}');
        print('[GAME] Вы можете вручную поделиться этим файлом');
      } catch (e2) {
        print('[GAME] Не удалось сохранить файл: $e2');
      }
    } catch (e) {
      print('[GAME] Ошибка при шаринге результатов: $e');
      print('[GAME] Тип ошибки: ${e.runtimeType}');
      
      // Пытаемся использовать альтернативный метод, если shareXFiles не работает
      try {
        final tempDir = await getTemporaryDirectory();
        final fileName = 'game_results_${DateTime.now().millisecondsSinceEpoch}.png';
        final file = File('${tempDir.path}/$fileName');
        final imageBytes = await generateResultsImage();
        await file.writeAsBytes(imageBytes);
        
        print('[GAME] Пытаемся использовать альтернативный метод шаринга...');
        // Альтернативный метод - шаринг текста с информацией о файле
        final shareText = '''Я прошел игру "Захвати Меня"!
Время: ${_formatTime(finalGameTime)}
Жизни: $finalPlayerHealth/${player.maxHealth}

Попробуй побить мой результат в игре!
${GameConstants.rustoreUrl}

Изображение сохранено: ${file.path}''';
        await Share.share(shareText);
        print('[GAME] Альтернативный метод сработал');
      } catch (e2) {
        print('[GAME] Альтернативный метод шаринга также не сработал: $e2');
        print('[GAME] Тип ошибки: ${e2.runtimeType}');
      }
    }
  }
}

