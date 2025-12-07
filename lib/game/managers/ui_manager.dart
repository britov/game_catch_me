import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import '../../utils/constants.dart';

/// Менеджер пользовательского интерфейса
class UIManager extends Component with HasGameReference {
  int starsCount = 0;
  int bossHealth = 0;
  int bossMaxHealth = 0;
  bool showBossHealth = false;
  bool showGameOver = false;
  bool showVictory = false;
  int playerHealth = 0;
  int playerMaxHealth = 0;

  UIManager() : super(priority: 10); // Высокий priority, чтобы UI отрисовывался поверх всех игровых объектов

  /// Установить количество звездочек
  void setStarsCount(int count) {
    starsCount = count;
  }

  /// Установить здоровье босса
  void setBossHealth(int health, int maxHealth) {
    bossHealth = health;
    bossMaxHealth = maxHealth;
    showBossHealth = true;
  }

  /// Скрыть индикатор здоровья босса
  void hideBossHealth() {
    showBossHealth = false;
  }

  /// Показать экран проигрыша
  void setShowGameOver() {
    showGameOver = true;
  }

  /// Скрыть экран проигрыша
  void setHideGameOver() {
    showGameOver = false;
  }

  /// Показать экран победы
  void setShowVictory() {
    showVictory = true;
  }

  /// Скрыть экран победы
  void setHideVictory() {
    showVictory = false;
  }

  /// Установить здоровье игрока
  void setPlayerHealth(int health, int maxHealth) {
    playerHealth = health;
    playerMaxHealth = maxHealth;
  }

  @override
  void render(Canvas canvas) {
    // Отрисовка счетчика звездочек (только в режиме игры, не в режиме босса)
    // Проверяем состояние игры через game reference
    final gameState = (game as dynamic).state;
    if (gameState != 'boss') {
      final textStyle = TextStyle(
        color: Colors.white,
        fontSize: 32,
        fontWeight: FontWeight.bold,
      );
      
      final textSpan = TextSpan(
        text: '⭐ $starsCount/${GameConstants.requiredStars}',
        style: textStyle,
      );
      
      final textPainter = TextPainter(
        text: textSpan,
        textAlign: TextAlign.left,
        textDirection: TextDirection.ltr,
      );
      
      textPainter.layout();
      textPainter.paint(canvas, const Offset(20, 20));
    }

    // Отрисовка здоровья игрока (в режиме босса)
    if (playerMaxHealth > 0) {
      const barWidth = 200.0;
      const barHeight = 25.0;
      const barX = 20.0;
      const barY = 70.0;

      // Фон полоски здоровья
      final bgPaint = Paint()..color = const Color(0xFF333333);
      canvas.drawRect(
        Rect.fromLTWH(barX, barY, barWidth, barHeight),
        bgPaint,
      );

      // Полоска здоровья
      final healthPercent = playerHealth / playerMaxHealth;
      final healthPaint = Paint()..color = Colors.green;
      canvas.drawRect(
        Rect.fromLTWH(barX, barY, barWidth * healthPercent, barHeight),
        healthPaint,
      );

      // Рамка
      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawRect(
        Rect.fromLTWH(barX, barY, barWidth, barHeight),
        borderPaint,
      );

      // Текст здоровья
      final healthTextStyle = TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      );
      
      final healthTextSpan = TextSpan(
        text: 'Игрок: $playerHealth/$playerMaxHealth',
        style: healthTextStyle,
      );
      
      final healthTextPainter = TextPainter(
        text: healthTextSpan,
        textAlign: TextAlign.left,
        textDirection: TextDirection.ltr,
      );
      
      healthTextPainter.layout();
      healthTextPainter.paint(
        canvas,
        Offset(barX, barY + barHeight + 5),
      );
    }

    // Отрисовка здоровья босса (если босс активен)
    if (showBossHealth && bossMaxHealth > 0) {
      final screenSize = game.size;
      const barWidth = 300.0;
      const barHeight = 30.0;
      final barX = (screenSize.x - barWidth) / 2;
      const barY = 20.0;

      // Фон полоски здоровья
      final bgPaint = Paint()..color = const Color(0xFF333333);
      canvas.drawRect(
        Rect.fromLTWH(barX, barY, barWidth, barHeight),
        bgPaint,
      );

      // Полоска здоровья
      final healthPercent = bossHealth / bossMaxHealth;
      final healthPaint = Paint()..color = Colors.red;
      canvas.drawRect(
        Rect.fromLTWH(barX, barY, barWidth * healthPercent, barHeight),
        healthPaint,
      );

      // Рамка
      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawRect(
        Rect.fromLTWH(barX, barY, barWidth, barHeight),
        borderPaint,
      );

      // Текст здоровья
      final healthTextStyle = TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      );
      
      final healthTextSpan = TextSpan(
        text: 'Босс: $bossHealth/$bossMaxHealth',
        style: healthTextStyle,
      );
      
      final healthTextPainter = TextPainter(
        text: healthTextSpan,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );
      
      healthTextPainter.layout();
      healthTextPainter.paint(
        canvas,
        Offset(screenSize.x / 2 - healthTextPainter.width / 2, barY + barHeight + 10),
      );
    }

    // Отрисовка экрана проигрыша
    if (showGameOver) {
      final screenSize = game.size;
      
      // Полупрозрачный черный фон
      final overlayPaint = Paint()..color = Colors.black.withValues(alpha: 0.7);
      canvas.drawRect(
        Rect.fromLTWH(0, 0, screenSize.x, screenSize.y),
        overlayPaint,
      );

      // Текст "Вы проиграли"
      final gameOverTextStyle = TextStyle(
        color: Colors.white,
        fontSize: 48,
        fontWeight: FontWeight.bold,
      );
      
      final gameOverTextSpan = TextSpan(
        text: 'Вы проиграли',
        style: gameOverTextStyle,
      );
      
      final gameOverTextPainter = TextPainter(
        text: gameOverTextSpan,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );
      
      gameOverTextPainter.layout();
      gameOverTextPainter.paint(
        canvas,
        Offset(
          screenSize.x / 2 - gameOverTextPainter.width / 2,
          screenSize.y / 2 - 50,
        ),
      );

      // Кнопка "Начать заново"
      const buttonWidth = 200.0;
      const buttonHeight = 60.0;
      final buttonX = (screenSize.x - buttonWidth) / 2;
      final buttonY = screenSize.y / 2 + 80.0;

      // Фон кнопки
      final buttonPaint = Paint()..color = const Color(0xFF4A90E2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(buttonX, buttonY, buttonWidth, buttonHeight),
          const Radius.circular(8),
        ),
        buttonPaint,
      );

      // Рамка кнопки
      final buttonBorderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(buttonX, buttonY, buttonWidth, buttonHeight),
          const Radius.circular(8),
        ),
        buttonBorderPaint,
      );

      // Текст кнопки
      final buttonTextStyle = TextStyle(
        color: Colors.white,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      );
      
      final buttonTextSpan = TextSpan(
        text: 'Начать заново',
        style: buttonTextStyle,
      );
      
      final buttonTextPainter = TextPainter(
        text: buttonTextSpan,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );
      
      buttonTextPainter.layout();
      buttonTextPainter.paint(
        canvas,
        Offset(
          buttonX + (buttonWidth - buttonTextPainter.width) / 2,
          buttonY + (buttonHeight - buttonTextPainter.height) / 2,
        ),
      );
    }

    // Отрисовка экрана победы
    if (showVictory) {
      final screenSize = game.size;
      
      // Полупрозрачный черный фон
      final overlayPaint = Paint()..color = Colors.black.withValues(alpha: 0.7);
      canvas.drawRect(
        Rect.fromLTWH(0, 0, screenSize.x, screenSize.y),
        overlayPaint,
      );

      // Текст "Ура, вы выиграли!"
      final victoryTextStyle = TextStyle(
        color: Colors.white,
        fontSize: 48,
        fontWeight: FontWeight.bold,
      );
      
      final victoryTextSpan = TextSpan(
        text: 'Ура, вы выиграли!',
        style: victoryTextStyle,
      );
      
      final victoryTextPainter = TextPainter(
        text: victoryTextSpan,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );
      
      victoryTextPainter.layout();
      victoryTextPainter.paint(
        canvas,
        Offset(
          screenSize.x / 2 - victoryTextPainter.width / 2,
          screenSize.y / 2 - 120,
        ),
      );

      // Кнопка "Поделиться"
      const buttonWidth = 250.0;
      const buttonHeight = 60.0;
      const buttonSpacing = 20.0;
      final buttonX = (screenSize.x - buttonWidth) / 2;
      final shareButtonY = screenSize.y / 2 + 20.0;
      final restartButtonY = shareButtonY + buttonHeight + buttonSpacing;

      // Фон кнопки "Поделиться"
      final shareButtonPaint = Paint()..color = const Color(0xFF4CAF50);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(buttonX, shareButtonY, buttonWidth, buttonHeight),
          const Radius.circular(8),
        ),
        shareButtonPaint,
      );

      // Рамка кнопки "Поделиться"
      final shareButtonBorderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(buttonX, shareButtonY, buttonWidth, buttonHeight),
          const Radius.circular(8),
        ),
        shareButtonBorderPaint,
      );

      // Текст кнопки "Поделиться"
      final shareButtonTextStyle = TextStyle(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      );
      
      final shareButtonTextSpan = TextSpan(
        text: 'Поделиться',
        style: shareButtonTextStyle,
      );
      
      final shareButtonTextPainter = TextPainter(
        text: shareButtonTextSpan,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );
      
      shareButtonTextPainter.layout();
      shareButtonTextPainter.paint(
        canvas,
        Offset(
          buttonX + (buttonWidth - shareButtonTextPainter.width) / 2,
          shareButtonY + (buttonHeight - shareButtonTextPainter.height) / 2,
        ),
      );

      // Фон кнопки "Начать снова"
      final restartButtonPaint = Paint()..color = const Color(0xFF4A90E2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(buttonX, restartButtonY, buttonWidth, buttonHeight),
          const Radius.circular(8),
        ),
        restartButtonPaint,
      );

      // Рамка кнопки "Начать снова"
      final restartButtonBorderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(buttonX, restartButtonY, buttonWidth, buttonHeight),
          const Radius.circular(8),
        ),
        restartButtonBorderPaint,
      );

      // Текст кнопки "Начать снова"
      final restartButtonTextStyle = TextStyle(
        color: Colors.white,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      );
      
      final restartButtonTextSpan = TextSpan(
        text: 'Начать снова',
        style: restartButtonTextStyle,
      );
      
      final restartButtonTextPainter = TextPainter(
        text: restartButtonTextSpan,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );
      
      restartButtonTextPainter.layout();
      restartButtonTextPainter.paint(
        canvas,
        Offset(
          buttonX + (buttonWidth - restartButtonTextPainter.width) / 2,
          restartButtonY + (buttonHeight - restartButtonTextPainter.height) / 2,
        ),
      );
    }
  }
}

