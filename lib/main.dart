import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flame/game.dart';
import 'package:yandex_mobileads/mobile_ads.dart';
import 'game/zahvati_mena_game.dart';
import 'utils/config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Инициализируем Yandex Mobile Ads SDK
  await MobileAds.initialize();
  
  // Устанавливаем альбомную ориентацию
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  
  // Скрываем системную панель навигации и статус-бар для полноэкранного режима
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Захвати Меня',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late ZahvatiMenaGame game;
  bool _showAds = true; // Показывать рекламу во время игры

  @override
  void initState() {
    super.initState();
    game = ZahvatiMenaGame();
    // Начинаем периодическую проверку состояния игры
    _startStateCheck();
  }
  
  void _startStateCheck() {
    // Проверяем состояние игры каждые 100мс
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        setState(() {
          _showAds = game.state == 'playing' || game.state == 'boss';
        });
        _startStateCheck(); // Продолжаем проверку
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Игра
          GameWidget<ZahvatiMenaGame>.controlled(
            gameFactory: () => game,
          ),
          // Рекламный баннер фиксированно внизу экрана
          if (_showAds)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                child: _AdBannerWidget(
                  adUnitId: AppConfig.adUnitId,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Виджет рекламного баннера
class _AdBannerWidget extends StatefulWidget {
  final String adUnitId;

  const _AdBannerWidget({required this.adUnitId});

  @override
  State<_AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<_AdBannerWidget> {
  @override
  Widget build(BuildContext context) {
    // ВАЖНО: Используйте правильный API Yandex Mobile Ads
    // Для тестирования показываем заглушку
    // В реальной реализации используйте AdaptiveInlineBanner или AdaptiveStickyBanner
    return Container(
      height: 50, // Стандартная высота баннера
      color: Colors.transparent,
      alignment: Alignment.center,
      child: Container(
        width: 320,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.1),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            'Реклама',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}
